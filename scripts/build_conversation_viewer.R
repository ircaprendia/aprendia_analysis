# aprendIA — annotated conversation viewer
#
# Renders one contact's full WhatsApp history as a standalone, self-contained HTML file
# in WhatsApp style, with aprendIA branding, automatic pattern flags, and per-message
# note fields that persist in the browser and export to markdown.
#
# Contains verbatim messages. Output goes to data/annotation/, inside the gitignored data/
# tree, so it is never committed even though it is meant to be shown.
#
# Set redact <- TRUE to mask teacher message text (bot text is product output, never masked)
# if the audience for a given copy should not see individual teachers' words. Default FALSE.
#
# Usage:  contact <- "CT8e12a6999d8bdf79"; source("scripts/nigeria/build_conversation_viewer.R")
# Or:     Rscript scripts/nigeria/build_conversation_viewer.R CT8e12a6999d8bdf79 [redact]

suppressMessages(library(tidyverse))

# ── Which contact ─────────────────────────────────────────────
args <- commandArgs(trailingOnly = TRUE)
if (!exists("contact")) {
  contact <- if (length(args) >= 1) args[1] else "CT8e12a6999d8bdf79"  # P8: three re-entry attempts
}
if (!exists("redact")) {
  redact <- length(args) >= 2 && tolower(args[2]) %in% c("redact", "true", "t", "1")
}

# ── Load ──────────────────────────────────────────────────────
msgs <- read_csv("data/clean_message_data.csv", show_col_types = FALSE) %>%
  filter(country == "nigeria", contact_id == contact) %>%
  arrange(time_corrected)

if (nrow(msgs) == 0) stop("No Nigeria messages found for contact_id ", contact)

# Session-type labels, where 03_classify has run
sess <- tryCatch(
  read_csv("data/nigeria/session_data.csv", show_col_types = FALSE) %>%
    filter(contact_id == contact) %>%
    select(session_id, session_type, subtype),
  error = function(e) tibble(session_id = integer(), session_type = character(), subtype = character())
)

# ── Automatic pattern flags ───────────────────────────────────
# The patterns behind briefing #6's Finding 1, so a reviewer can see them in situ
# rather than taking the counts on trust. Each is the same regex used for the
# population figures in that note.
flag_for <- function(message, direction) {
  if (is.na(message) || direction != "Outgoing") return(NA_character_)
  if (str_detect(message, regex("valid option|didn.t catch that|not one of the available", ignore_case = TRUE)))
    return("rejected|Input refused as invalid")
  if (str_detect(message, regex("privacy|personal details|do not share|I am an AI", ignore_case = TRUE)))
    return("consent|Consent / privacy sequence")
  if (str_detect(message, regex("Ready to begin", ignore_case = TRUE)))
    return("gate|Onboarding gate")
  if (str_detect(message, regex("Module 1", ignore_case = TRUE)) &&
      str_detect(message, regex("Sense of Control|Creating Safety and Predictability", ignore_case = TRUE)))
    return("module1|Classroom Mgmt Module 1 opening")
  if (str_detect(message, regex("you.?ve selected|you have selected", ignore_case = TRUE)))
    return("selected|Course selection confirmed")
  if (str_detect(message, regex("what is your gender", ignore_case = TRUE)))
    return("onboarding|Onboarding question")
  NA_character_
}

esc <- function(x) {
  x <- replace_na(as.character(x), "")
  x <- str_replace_all(x, "&", "&amp;")
  x <- str_replace_all(x, "<", "&lt;")
  x <- str_replace_all(x, ">", "&gt;")
  x <- str_replace_all(x, "\n", "<br>")
  x
}

msgs <- msgs %>%
  rowwise() %>%
  mutate(flag = flag_for(message, direction)) %>%
  ungroup() %>%
  mutate(
    flag_key   = if_else(is.na(flag), NA_character_, str_extract(flag, "^[^|]+")),
    flag_label = if_else(is.na(flag), NA_character_, str_remove(flag, "^[^|]+\\|")),
    day        = as.Date(time_corrected),
    clock      = format(time_corrected, "%H:%M")
  ) %>%
  left_join(sess, by = "session_id")

# ── Build the message stream ──────────────────────────────────
parts <- character(0)
last_session <- NA_integer_
last_day <- as.Date(NA)

for (i in seq_len(nrow(msgs))) {
  r <- msgs[i, ]

  if (is.na(last_session) || r$session_id != last_session) {
    stype <- if (!is.na(r$session_type)) r$session_type else "unclassified"
    ssub  <- if (!is.na(r$subtype)) paste0(" · ", esc(r$subtype)) else ""
    parts <- c(parts, sprintf(
      '<div class="sess"><span class="sess-n">Session %s</span><span class="sess-meta">%s%s</span><span class="sess-date">%s</span></div>',
      r$session_id, esc(stype), ssub, format(r$day, "%d %b %Y")
    ))
    last_session <- r$session_id
  } else if (!is.na(last_day) && r$day != last_day) {
    parts <- c(parts, sprintf('<div class="daybreak">%s</div>', format(r$day, "%d %b %Y")))
  }
  last_day <- r$day

  side <- if (r$direction == "Incoming") "teacher" else "bot"
  who  <- if (r$direction == "Incoming") "Teacher" else "aprendIA"

  flag_html <- if (!is.na(r$flag_key)) {
    sprintf('<div class="flag flag-%s">%s</div>', r$flag_key, esc(r$flag_label))
  } else ""

  body <- if (redact && r$direction == "Incoming") {
    n <- str_length(replace_na(r$message, ""))
    sprintf('<span class="redacted">[teacher message redacted — %d characters]</span>', n)
  } else esc(r$message)
  if (body == "") body <- '<span class="empty">[empty message]</span>'

  status_html <- if (!is.na(r$status) && r$status != "Received" && r$direction == "Incoming") {
    sprintf('<span class="status">%s</span>', esc(r$status))
  } else ""

  parts <- c(parts, sprintf(
    '<div class="row %s" id="m%d">
       %s
       <div class="bubble">
         <div class="who">%s</div>
         <div class="text">%s</div>
         <div class="meta">%s %s</div>
         <button class="note-btn" onclick="toggleNote(%d)">note</button>
         <div class="note-wrap" id="nw%d"><textarea class="note" id="n%d" data-mid="%d"
              placeholder="Note on this message…" oninput="saveNotes()"></textarea></div>
       </div>
     </div>',
    side, i, flag_html, who, body, r$clock, status_html, i, i, i, i
  ))
}

stream <- paste(parts, collapse = "\n")

# ── Header stats ──────────────────────────────────────────────
n_in  <- sum(msgs$direction == "Incoming")
n_out <- sum(msgs$direction == "Outgoing")
span  <- sprintf("%s – %s", format(min(msgs$day), "%d %b %Y"), format(max(msgs$day), "%d %b %Y"))
n_sess <- n_distinct(msgs$session_id)
flag_counts <- msgs %>% filter(!is.na(flag_label)) %>% count(flag_label, sort = TRUE)
flag_summary <- if (nrow(flag_counts) > 0) {
  paste(sprintf("%s &times;%d", flag_counts$flag_label, flag_counts$n), collapse = " &nbsp;·&nbsp; ")
} else "none detected"

# ── Assemble HTML ─────────────────────────────────────────────
html <- sprintf('<!DOCTYPE html>
<html lang="en"><head><meta charset="utf-8">
<title>aprendIA — conversation review — %s</title>
<style>
  :root{
    --green:#3CC98A; --green100:#CBEFDF; --green800:#156944;
    --teal:#17B8CC; --teal100:#BCEDF4;
    --violet:#6A5CE8; --violet100:#DDD9FB;
    --amber:#F5A623; --amber100:#FCE5BE;
    --red:#E03A3A;
    --slate:#1F303F; --slate200:#B8C3CE; --slate50:#F3F5F7;
  }
  *{box-sizing:border-box}
  body{margin:0;font-family:Inter,-apple-system,Segoe UI,Roboto,sans-serif;
       background:var(--slate50);color:var(--slate);font-size:14px;line-height:1.5}
  header{background:var(--slate);color:#fff;padding:18px 24px;position:sticky;top:0;z-index:10;
         box-shadow:0 2px 8px rgba(0,0,0,.15)}
  header h1{margin:0;font-size:17px;font-weight:700}
  header h1 .brand{color:var(--green)}
  header .sub{font-size:12px;opacity:.75;margin-top:4px}
  header .flags{font-size:11px;margin-top:8px;opacity:.9}
  .wrap{max-width:860px;margin:0 auto;padding:20px 16px 120px}
  .pii{background:#FFF4E5;border-left:4px solid var(--amber);padding:10px 14px;font-size:12px;
       margin-bottom:18px;border-radius:4px}
  .sess{display:flex;align-items:center;gap:10px;margin:26px 0 12px;font-size:11px;
        text-transform:uppercase;letter-spacing:.06em}
  .sess-n{background:var(--slate);color:#fff;padding:3px 9px;border-radius:10px;font-weight:700}
  .sess-meta{color:var(--violet);font-weight:600}
  .sess-date{margin-left:auto;color:#7b8794}
  .daybreak{text-align:center;font-size:11px;color:#7b8794;margin:14px 0}
  .row{display:flex;margin:8px 0;flex-direction:column}
  .row.teacher{align-items:flex-end}
  .row.bot{align-items:flex-start}
  .bubble{max-width:76%%;padding:9px 12px 26px;border-radius:10px;position:relative;
          box-shadow:0 1px 1px rgba(0,0,0,.08);word-wrap:break-word}
  .teacher .bubble{background:var(--green100);border-bottom-right-radius:2px}
  .bot .bubble{background:#fff;border-bottom-left-radius:2px}
  .who{font-size:10px;font-weight:700;text-transform:uppercase;letter-spacing:.05em;
       color:var(--green800);margin-bottom:3px}
  .bot .who{color:var(--teal)}
  .text{white-space:pre-wrap}
  .meta{position:absolute;bottom:6px;right:12px;font-size:10px;color:#8b97a3}
  .status{color:var(--red);font-weight:600}
  .empty{color:var(--red);font-style:italic}
  .redacted{color:#8b97a3;font-style:italic}
  .flag{font-size:10px;font-weight:700;text-transform:uppercase;letter-spacing:.05em;
        padding:3px 8px;border-radius:4px;margin-bottom:3px;display:inline-block}
  .flag-rejected{background:#FBD9D9;color:#8C1A1A}
  .flag-consent{background:var(--violet100);color:#2A2282}
  .flag-gate{background:var(--amber100);color:#784B07}
  .flag-module1{background:var(--teal100);color:#065B67}
  .flag-selected{background:var(--green100);color:var(--green800)}
  .flag-onboarding{background:#E4E8EC;color:var(--slate)}
  .note-btn{position:absolute;bottom:4px;left:10px;font-size:10px;border:none;background:none;
            color:#9aa5b1;cursor:pointer;padding:2px}
  .note-btn:hover{color:var(--violet);text-decoration:underline}
  .note-wrap{display:none;margin-top:8px}
  .note-wrap.open{display:block}
  .note{width:100%%;min-height:54px;font-family:inherit;font-size:13px;padding:7px;
        border:1px solid var(--violet);border-radius:5px;resize:vertical;background:#FCFBFF}
  .note.has{background:var(--violet100)}
  footer{position:fixed;bottom:0;left:0;right:0;background:#fff;border-top:1px solid var(--slate200);
         padding:10px 16px;display:flex;gap:10px;align-items:center;justify-content:center;
         box-shadow:0 -2px 8px rgba(0,0,0,.06)}
  footer textarea{flex:1;max-width:520px;min-height:38px;font-family:inherit;font-size:13px;
                  padding:7px;border:1px solid var(--slate200);border-radius:5px;resize:vertical}
  button.act{background:var(--green);color:#fff;border:none;padding:9px 16px;border-radius:5px;
             font-weight:600;cursor:pointer;font-size:13px}
  button.act:hover{background:var(--green800)}
  button.ghost{background:#fff;color:var(--slate);border:1px solid var(--slate200)}
  #saved{font-size:11px;color:#7b8794;min-width:80px}
</style></head>
<body>
<header>
  <h1><span class="brand">aprendIA</span> — conversation review</h1>
  <div class="sub">%s &nbsp;·&nbsp; %s &nbsp;·&nbsp; %d sessions &nbsp;·&nbsp; %d messages (%d teacher / %d bot)</div>
  <div class="flags"><strong>Auto-flagged:</strong> %s</div>
</header>
<div class="wrap">
  <div class="pii"><strong>What this is:</strong> one teacher\'s complete history with aprendIA, as it
  happened, with the patterns from briefing #6 flagged automatically. Click <em>note</em> on any message
  to annotate it — notes save in this browser and export to markdown. Nothing is sent anywhere.</div>
  %s
</div>
<footer>
  <span id="saved">not saved yet</span>
  <textarea id="overall" placeholder="Overall note on this conversation…" oninput="saveNotes()"></textarea>
  <button class="act" onclick="exportNotes()">Export notes</button>
  <button class="act ghost" onclick="clearNotes()">Clear</button>
</footer>
<script>
  var KEY = "aprendia-notes-%s";
  function toggleNote(i){
    var w=document.getElementById("nw"+i);
    w.classList.toggle("open");
    if(w.classList.contains("open")) document.getElementById("n"+i).focus();
  }
  function saveNotes(){
    var d={overall:document.getElementById("overall").value,msgs:{}};
    document.querySelectorAll("textarea.note").forEach(function(t){
      if(t.value.trim()!==""){ d.msgs[t.dataset.mid]=t.value; t.classList.add("has"); }
      else t.classList.remove("has");
    });
    localStorage.setItem(KEY,JSON.stringify(d));
    document.getElementById("saved").textContent="saved "+new Date().toLocaleTimeString();
  }
  function loadNotes(){
    var raw=localStorage.getItem(KEY); if(!raw) return;
    try{ var d=JSON.parse(raw); }catch(e){ return; }
    document.getElementById("overall").value=d.overall||"";
    Object.keys(d.msgs||{}).forEach(function(mid){
      var t=document.getElementById("n"+mid);
      if(t){ t.value=d.msgs[mid]; t.classList.add("has");
             document.getElementById("nw"+mid).classList.add("open"); }
    });
    document.getElementById("saved").textContent="loaded saved notes";
  }
  function exportNotes(){
    var raw=localStorage.getItem(KEY); var d=raw?JSON.parse(raw):{overall:"",msgs:{}};
    var out="# Conversation review notes\\n\\n- Contact: %s\\n- Span: %s\\n- Exported: "+new Date().toISOString()+"\\n\\n";
    if((d.overall||"").trim()!=="") out+="## Overall\\n\\n"+d.overall+"\\n\\n";
    var keys=Object.keys(d.msgs||{}).sort(function(a,b){return a-b;});
    if(keys.length){
      out+="## Per-message notes\\n\\n";
      keys.forEach(function(k){
        var row=document.getElementById("m"+k);
        var who=row.querySelector(".who").textContent;
        var txt=row.querySelector(".text").innerText.replace(/\\s+/g," ").slice(0,160);
        var fl=row.querySelector(".flag");
        out+="### Message "+k+" — "+who+(fl?" ["+fl.textContent+"]":"")+"\\n\\n";
        out+="> "+txt+"\\n\\n"+d.msgs[k]+"\\n\\n";
      });
    }
    var b=new Blob([out],{type:"text/markdown"}); var a=document.createElement("a");
    a.href=URL.createObjectURL(b); a.download="review-notes-%s.md"; a.click();
  }
  function clearNotes(){
    if(!confirm("Clear all notes for this conversation? This cannot be undone.")) return;
    localStorage.removeItem(KEY); location.reload();
  }
  loadNotes();
</script>
</body></html>',
  contact, contact, span, n_sess, nrow(msgs), n_in, n_out, flag_summary, stream,
  contact, contact, span, contact
)

# ── Write ─────────────────────────────────────────────────────
dir.create("data/annotation", recursive = TRUE, showWarnings = FALSE)
out <- file.path("data/annotation", paste0("conversation_", contact, ".html"))
writeLines(html, out, useBytes = TRUE)

cat("Wrote", out, "\n")
cat(sprintf("  %s | %d sessions | %d messages (%d teacher / %d bot)\n", span, n_sess, nrow(msgs), n_in, n_out))
if (nrow(flag_counts) > 0) {
  cat("  Auto-flagged:\n")
  for (i in seq_len(nrow(flag_counts))) cat(sprintf("    %-38s %d\n", flag_counts$flag_label[i], flag_counts$n[i]))
}
cat("\nOpen with:  open ", out, "\n", sep = "")
