# build_gold_sample.R
# Generates a BLIND, offline gold-standard labelling set for the event schema.
# You run this locally — it reads the raw messages (PII), which never leave your machine.
#
# Writes three files into ai_led_analysis/event_schema/gold_standard/:
#   1. gold_label_tool.html    — self-contained blind labeller. Open in any browser, works
#                                offline. Shows raw message threads with NO detector output;
#                                you record the events you see. Onboarding is drilled to a
#                                per-question panel (raw answer + normalised value). Autosaves
#                                to the browser and exports your labels as a CSV.
#   2. gold_sample_sessions.csv — the same sampled threads as a flat table (backup: label in
#                                Excel if the HTML misbehaves).
#   3. gold_answer_key.csv      — the detector's output for these sessions. DO NOT OPEN until
#                                after you have labelled. Opening it first destroys the blind.
#
# Scope: ~40 sessions, stratified to cover every event family and oversample rare/hard cases.
# This is the rater-1 pass of the double-label reliability round (validation_plan §5, §7).

suppressMessages({
  library(tidyverse)
  library(jsonlite)
})

set.seed(506)  # reproducible draw (matches clustering_seed convention)

out_dir <- "ai_led_analysis/event_schema/gold_standard"

# ---- load ----
es <- read_csv("data/nigeria/event_schema.csv", show_col_types = FALSE)
msg <- read_csv("data/nigeria/clean_message_data.csv", show_col_types = FALSE,
                col_select = c(contact_id, session_id, direction, message,
                               message_corrected, time_corrected, message_num))

# message text to show the rater: prefer the corrected/cleaned text, fall back to raw
msg <- msg %>%
  mutate(text = coalesce(message_corrected, message)) %>%
  filter(!is.na(text), text != "")

# ---- 1. map events to sessions and tag hard cases ----
maths_collision_titles <- c("Understanding Numbers", "Number Operations", "Problem Solving")  # 3 Math titles that collide (see fixed_strings.md); edit if names differ

ev <- es %>%
  mutate(
    family = case_when(
      event_type %in% c("course_start") ~ "course_start",
      event_type %in% c("course_complete") ~ "course_complete",
      event_type %in% c("module_complete") ~ "module_complete",
      event_type %in% c("deep_dive_complete", "module_or_deepdive_complete") ~ "deep_dive",
      event_type %in% c("gender_reported","grade_level_reported","class_size_reported",
                        "student_ages_reported","materials_tier_reported","learner_level_reported",
                        "main_challenge_reported","materials_reported","priority_outcome_reported") ~ "onboarding",
      event_type %in% c("quiz_interaction") ~ "quiz_interaction",
      event_type %in% c("quiz_question_feedback") ~ "quiz_feedback",
      event_type %in% c("quiz_content_generated") ~ "quiz_content",
      event_type %in% c("challenge_delivered") ~ "challenge",
      event_type %in% c("energizer_delivered") ~ "energizer",
      event_type %in% c("wellbeing_moment_delivered") ~ "wellbeing",
      event_type %in% c("toolkit_content_delivered") ~ "toolkit_content",
      TRUE ~ "other"
    )
  )

sess_of <- function(df) df %>% distinct(contact_id, session_id)
pool <- function(fam) ev %>% filter(family == fam) %>% sess_of()
pick <- function(df, n) { df <- distinct(df); if (nrow(df) <= n) df else slice_sample(df, n = n) }

# rare families: take up to a generous cap (census-lite)
rare <- bind_rows(
  pick(pool("course_complete"), 8),
  pick(pool("deep_dive"), 4),
  pick(pool("toolkit_content"), 4),
  pick(pool("wellbeing"), 4)
)

# quiz_interaction: oversample the low-confidence (quiz-vs-resource boundary) cases
quiz_hard <- ev %>%
  filter(family == "quiz_interaction", !is.na(confidence), confidence <= 0.6) %>% sess_of()
# module_complete: oversample the Maths collision titles
mod_hard <- ev %>%
  filter(family == "module_complete", str_detect(value %||% "", str_c(maths_collision_titles, collapse = "|"))) %>%
  sess_of()

common <- bind_rows(
  pick(pool("onboarding"), 6),          # spans both script generations
  pick(pool("quiz_interaction"), 4),
  pick(quiz_hard, 3),
  pick(pool("quiz_feedback"), 3),
  pick(pool("module_complete"), 3),
  pick(mod_hard, 2),
  pick(pool("challenge"), 3),
  pick(pool("energizer"), 2),
  pick(pool("course_start"), 3)
)

# negatives: sessions from event-having contacts that carry NO detected event
event_sessions <- ev %>% sess_of()
neg_pool <- msg %>%
  distinct(contact_id, session_id) %>%
  anti_join(event_sessions, by = c("contact_id", "session_id")) %>%
  semi_join(distinct(ev, contact_id), by = "contact_id")
negatives <- pick(neg_pool, 6)

sample_sessions <- bind_rows(rare, common, negatives) %>%
  distinct(contact_id, session_id) %>%
  slice_sample(prop = 1) %>%
  mutate(sample_id = row_number())

cat(sprintf("Sampled %d sessions.\n", nrow(sample_sessions)))

# ---- 2. attach ordered message threads ----
threads <- sample_sessions %>%
  left_join(msg, by = c("contact_id", "session_id")) %>%
  arrange(sample_id, message_num, time_corrected) %>%
  mutate(sender = if_else(direction == "Incoming", "Teacher", "Bot")) %>%
  select(sample_id, sender, text, time_corrected)

# ---- 3. write CSV backup (flat) ----
write_csv(threads, file.path(out_dir, "gold_sample_sessions.csv"))

# ---- 4. write answer key (detector output) — DO NOT OPEN until after labelling ----
answer_key <- sample_sessions %>%
  left_join(es, by = c("contact_id", "session_id")) %>%
  select(sample_id, contact_id, session_id, event_type, value, detection_method, confidence) %>%
  arrange(sample_id)
write_csv(answer_key, file.path(out_dir, "gold_answer_key.csv"))

# ---- 5. build the self-contained blind HTML labeller ----
# onboarding questions, drilled: each carries a question hint and (for enums) allowed values
onb_fields <- list(
  list(t = "gender_reported",          q = "teacher's gender",                       opts = c("female","male","other","prefer_not_to_say")),
  list(t = "grade_level_reported",     q = "grade / level of students",              opts = NULL),
  list(t = "student_ages_reported",    q = "ages of students",                       opts = NULL),
  list(t = "class_size_reported",      q = "number of students in the class",        opts = NULL),
  list(t = "materials_tier_reported",  q = "materials level (multiple choice)",       opts = c("very_limited","few_materials","some_teaching_aids","many_materials")),
  list(t = "learner_level_reported",   q = "learner level (multiple choice)",         opts = c("needs_extra_help","mixed_levels","mostly_following","mostly_advanced")),
  list(t = "main_challenge_reported",  q = "biggest classroom challenge (free text)", opts = NULL),
  list(t = "materials_reported",       q = "materials available (free text)",         opts = NULL),
  list(t = "priority_outcome_reported",q = "priority outcome (free text)",            opts = NULL)
)
onb_types <- vapply(onb_fields, function(f) f$t, character(1))
other_types <- c("course_start","course_complete","module_complete","deep_dive_complete",
                 "module_or_deepdive_complete","quiz_interaction","quiz_question_feedback",
                 "quiz_content_generated","challenge_delivered","energizer_delivered",
                 "wellbeing_moment_delivered","toolkit_content_delivered")

# literal (non-regex, non-sprintf) placeholder replace — safe against %, \, and $ in data
lit_replace <- function(x, pat, rep) paste(strsplit(x, pat, fixed = TRUE)[[1]], collapse = rep)

sessions_json <- threads %>%
  group_by(sample_id) %>%
  summarise(messages = list(tibble(sender = sender, text = text)), .groups = "drop") %>%
  arrange(sample_id) %>%
  transmute(sample_id, messages) %>%
  toJSON(auto_unbox = TRUE)
onb_json <- toJSON(onb_fields, auto_unbox = TRUE, null = "null")
other_json <- toJSON(other_types, auto_unbox = TRUE)

# neutralise any "</script>" that could appear inside real message text
sessions_json <- lit_replace(as.character(sessions_json), "</", "<\\/")
onb_json <- lit_replace(as.character(onb_json), "</", "<\\/")
other_json <- lit_replace(as.character(other_json), "</", "<\\/")

html <- '<!doctype html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>Event-schema gold-standard labeller</title>
<style>
:root{--bg:#f7f8fa;--card:#fff;--ink:#1F303F;--muted:#6b7a86;--green:#3CC98A;--teal:#17B8CC;--line:#e2e6ea}
*{box-sizing:border-box}body{margin:0;font-family:Inter,system-ui,sans-serif;background:var(--bg);color:var(--ink);line-height:1.45}
header{position:sticky;top:0;background:var(--ink);color:#fff;padding:12px 18px;display:flex;gap:16px;align-items:center;z-index:10;flex-wrap:wrap}
header b{font-size:15px}header .prog{color:#cfe;font-size:13px}
button{font:inherit;border:0;border-radius:8px;padding:9px 16px;cursor:pointer;background:var(--green);color:#062;font-weight:600}
button.sec{background:#33475a;color:#fff}
main{max-width:920px;margin:0 auto;padding:18px}
.sess{background:var(--card);border:1px solid var(--line);border-radius:12px;margin:0 0 26px;overflow:hidden}
.sess h2{margin:0;padding:12px 16px;background:#eef1f4;font-size:14px;border-bottom:1px solid var(--line)}
.thread{padding:14px 16px;max-height:340px;overflow:auto;background:#fbfcfd}
.msg{margin:0 0 8px;display:flex}.msg .b{padding:8px 12px;border-radius:12px;max-width:78%;white-space:pre-wrap;font-size:14px}
.Teacher{justify-content:flex-end}.Teacher .b{background:var(--teal);color:#032b31}
.Bot .b{background:#eceff2}
.msg .who{font-size:11px;color:var(--muted);margin:0 8px;align-self:center}
.lab{padding:12px 16px;border-top:1px solid var(--line)}
.lab .sec-h{margin:14px 0 8px;font-weight:700;font-size:13px}
.lab .sec-h:first-child{margin-top:0}
.onb{display:grid;grid-template-columns:22px 210px 1fr;gap:6px 10px;align-items:start;margin-bottom:8px;font-size:13px}
.onb .q{color:var(--muted);font-size:11px}
.onb .vv{display:flex;flex-direction:column;gap:5px}
.et{display:grid;grid-template-columns:22px 1fr 1.2fr;gap:6px 8px;align-items:center;margin-bottom:5px;font-size:13px}
input[type=text],select{width:100%;padding:5px 8px;border:1px solid var(--line);border-radius:6px;font:inherit;background:#fff}
label{cursor:pointer}
textarea{width:100%;min-height:44px;margin-top:10px;padding:6px 8px;border:1px solid var(--line);border-radius:6px;font:inherit}
</style></head><body>
<header>
  <b>Event-schema gold-standard labeller</b>
  <span class="prog" id="prog"></span>
  <span style="flex:1"></span>
  <button onclick="expo()">Export labels CSV</button>
  <button class="sec" onclick="if(confirm(\'Clear all saved labels?\'))clr()">Reset</button>
</header>
<main>
<p style="font-size:13px;color:#6b7a86">Read each thread and record what you see. For onboarding, tick each question the bot actually asked, put the teacher&#39;s raw answer, and choose/type the normalised value. For other events, tick what occurred and add a value. Label from the thread alone — do not open the answer key. Work autosaves in this browser; still hit <b>Export labels CSV</b> before closing.</p>
<div id="app"></div>
<button onclick="expo()">Export labels CSV</button>
</main>
<script>
const SESSIONS=__SESSIONS__, ONB=__ONB__, OTHER=__OTHER__, KEY="gold_labels_v2";
let state=JSON.parse(localStorage.getItem(KEY)||"{}");
function save(){localStorage.setItem(KEY,JSON.stringify(state));prog();}
function prog(){const t=SESSIONS.length,d=Object.keys(state).filter(function(k){return state[k]&&state[k].__touched;}).length;document.getElementById("prog").textContent=d+" / "+t+" sessions labelled";}
function clr(){state={};save();render();}
function mk(tag,cls){var e=document.createElement(tag);if(cls)e.className=cls;return e;}
function render(){
  var app=document.getElementById("app");app.innerHTML="";
  SESSIONS.forEach(function(s){
    var id=s.sample_id;var st=state[id]||(state[id]={});
    var sess=mk("div","sess");
    var h=mk("h2");h.textContent="Session "+id+"  ("+s.messages.length+" messages)";sess.appendChild(h);
    var th=mk("div","thread");
    s.messages.forEach(function(m){var row=mk("div","msg "+(m.sender==="Teacher"?"Teacher":"Bot"));
      var who=mk("span","who");who.textContent=m.sender;
      var b=mk("div","b");b.textContent=m.text;
      if(m.sender==="Teacher"){row.appendChild(b);row.appendChild(who);}else{row.appendChild(who);row.appendChild(b);}
      th.appendChild(row);});
    sess.appendChild(th);
    var lab=mk("div","lab");
    var oh=mk("div","sec-h");oh.textContent="Onboarding — per question asked:";lab.appendChild(oh);
    ONB.forEach(function(f){var t=f.t;st[t]=st[t]||{};
      var row=mk("div","onb");
      var cb=mk("input");cb.type="checkbox";cb.checked=!!st[t].occ;
      var lbw=mk("div");var lb=mk("label");lb.innerHTML="<b>"+t+"</b>";var q=mk("div","q");q.textContent=f.q;lbw.appendChild(lb);lbw.appendChild(q);
      var vv=mk("div","vv");
      var raw=mk("input");raw.type="text";raw.placeholder="raw answer (what the teacher typed)";raw.value=st[t].raw||"";
      var val;
      if(f.opts){val=mk("select");var o0=mk("option");o0.value="";o0.textContent="— normalised value —";val.appendChild(o0);
        f.opts.forEach(function(o){var op=mk("option");op.value=o;op.textContent=o;val.appendChild(op);});val.value=st[t].val||"";}
      else{val=mk("input");val.type="text";val.placeholder="normalised value";val.value=st[t].val||"";}
      cb.onchange=function(){st[t].occ=cb.checked;st.__touched=true;save();};
      raw.oninput=function(){st[t].raw=raw.value;st.__touched=true;save();};
      var setv=function(){st[t].val=val.value;st.__touched=true;save();};val.oninput=setv;val.onchange=setv;
      vv.appendChild(raw);vv.appendChild(val);
      row.appendChild(cb);row.appendChild(lbw);row.appendChild(vv);lab.appendChild(row);
    });
    var ph=mk("div","sec-h");ph.textContent="Other events observed:";lab.appendChild(ph);
    OTHER.forEach(function(t){st[t]=st[t]||{};
      var row=mk("div","et");
      var cb=mk("input");cb.type="checkbox";cb.checked=!!st[t].occ;
      var lb=mk("label");lb.textContent=t;
      var tx=mk("input");tx.type="text";tx.placeholder="value (course / role / correct-incorrect / etc.)";tx.value=st[t].val||"";
      cb.onchange=function(){st[t].occ=cb.checked;st.__touched=true;save();};
      tx.oninput=function(){st[t].val=tx.value;st.__touched=true;save();};
      row.appendChild(cb);row.appendChild(lb);row.appendChild(tx);lab.appendChild(row);
    });
    var note=mk("textarea");note.placeholder="Notes / anything ambiguous (most valuable output of this pass)";note.value=st.__note||"";
    note.oninput=function(){st.__note=note.value;st.__touched=true;save();};
    lab.appendChild(note);sess.appendChild(lab);
    app.appendChild(sess);
  });
  prog();
}
function cell(c){c=String(c==null?"":c);var q=String.fromCharCode(34),nl=String.fromCharCode(10);
  if(c.indexOf(",")>=0||c.indexOf(q)>=0||c.indexOf(nl)>=0){return q+c.split(q).join(q+q)+q;}return c;}
function expo(){
  var rows=[["sample_id","event_type","occurred","raw_answer","value","session_notes"]];
  SESSIONS.forEach(function(s){var id=s.sample_id,st=state[id]||{};
    var emit=function(t){var e=st[t]||{};if(e.occ||e.val||e.raw){rows.push([id,t,e.occ?1:0,e.raw||"",e.val||"",st.__note||""]);}};
    ONB.forEach(function(f){emit(f.t);});OTHER.forEach(emit);
    var any=ONB.some(function(f){var e=st[f.t]||{};return e.occ||e.val||e.raw;})||OTHER.some(function(t){var e=st[t]||{};return e.occ||e.val;});
    if(st.__touched&&!any){rows.push([id,"__none__",0,"","",st.__note||""]);}
  });
  var csv=rows.map(function(r){return r.map(cell).join(",");}).join(String.fromCharCode(10));
  var a=mk("a");a.href=URL.createObjectURL(new Blob([csv],{type:"text/csv"}));a.download="gold_labels.csv";a.click();
}
render();
</script></body></html>'

html <- lit_replace(html, "__SESSIONS__", sessions_json)
html <- lit_replace(html, "__ONB__", onb_json)
html <- lit_replace(html, "__OTHER__", other_json)

writeLines(html, file.path(out_dir, "gold_label_tool.html"))

cat("Wrote:\n",
    " -", file.path(out_dir, "gold_label_tool.html"), "(open this to label)\n",
    " -", file.path(out_dir, "gold_sample_sessions.csv"), "(Excel backup)\n",
    " -", file.path(out_dir, "gold_answer_key.csv"), "(DO NOT open until done)\n")
