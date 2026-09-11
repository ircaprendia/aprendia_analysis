# Event schema — lessons and gotchas

Read this before trusting or extending the event schema. Each lesson was paid for with a
real defect; the design doc and `event_schema_fixed_strings.md` hold the detail, this page
holds the transferable principle. Written 2026-07-09 after the Band C validation sweep.

## 1. Both course generations are live at once — enumerate from data, not the spec

The single most expensive assumption was that the current (v2) course structure is canonical.
It is not. The v1 and v2 generations run simultaneously in the live data, and the v1 titles
are not rare relics — "Sense of Control" (a v1 Classroom module) is the **most common**
classroom module title in the whole dataset, appearing 1,541 times. Because it was absent
from the v2-only title lookup, every Classroom completion arrived untagged and was silently
mis-attributed to whatever other course shared the session (BF-1). The fix was to add the v1
titles as course anchors, found by extracting titles from 60,000 real messages.

**Principle:** build detection against what the data actually contains, established by reading
it, not against the current product spec. The spec tells you what the bot is meant to send
now; the data tells you what teachers actually received across the whole window.

## 2. A validation must exercise the exact code path it claims to test

The completion course-backfill was reported as "165/165 clean." That check compared the
inferred course against the module title in the same message — but only on rows that *had* a
recognised title, which are exactly the rows the backfill never touches. It measured an
adjacent path and looked like proof. The backfilled rows themselves were later measured at
~77%, and the systematic Classroom error only surfaced then.

**Principle:** before believing a validation number, confirm the sample is drawn from the
population the change affects. A check that can't fail on the broken path proves nothing.

## 3. Precision and recall are separate measurements; neither implies the other

A clean precision spot-check says nothing about what the detector misses, and a good recall
figure says nothing about how much junk it lets in. This recurs across the whole build: the
`mod5` regex bug, the 42× `module_complete` undercount, the quiz feedback detector that
scored 100% precision while missing half of all wrong-answer turns (QF-1).

**Principle:** every detector needs both a precision check (sample what it flagged) and a
recall check (find true events independently of the detector, usually from a different
signal). Report them separately. One without the other is half a validation.

## 4. A stage-1 miss is unrecoverable, so a silent drop is a recall bug

The pipeline is a high-recall R prefilter feeding an LLM that judges and refines. The LLM can
throw back a false positive, but it can never classify an event the prefilter never surfaced
— so stage-1 recall is the ceiling on the entire system. QI-1 was the inverse failure: the
LLM correctly judged 528 messages "not a quiz," but a merge gap discarded that verdict and
the raw placeholder survived as a false quiz. A dropped judgment is as damaging as a missed
detection.

**Principle:** give recall to the cheap wide stage and precision to the LLM; and audit the
merge, because a verdict that is computed but not applied is invisible until you count.

## 5. R for fixed text, LLM for judgment — decide per variable, up front

The escalation from regex to LLM is not "tune R until returns fall, then reach for the LLM."
It is a sorting decision made in advance: lexically fixed signals (menu lines, structural
slot labels) are R's; semantic judgments (is this quiz for the teacher or their pupils; is
this completion core or a deep dive) are the LLM's, and no amount of regex tuning will close
them, because the bot is *instructed* to reword everything per teacher.

**Principle:** classify each variable as fixed-text or judgment before building, and don't
spend effort tuning regex against a distinction that is inherently semantic.

## 6. Small development test batches are not validation

Every LLM job "had been checked" — a 15-row batch here, a 20-row batch there, escape-hatch
review of the categories. None of it measured accuracy against a labelled truth set, so the
whole L2 (value-accuracy) layer stood at zero measured confidence despite feeling tested.
The first real L2 numbers came only from the deliberate sweep (and were reassuring: toolkit
branch 60/60 and 110/110).

**Principle:** a batch that shaped a prompt is not a batch that scores it. Value accuracy is
unknown until measured against a frozen, independent labelled set — see
`event_schema_validation_plan.md`.

## 7. Read real examples before trusting any pattern

The thread under all of the above: the defects that survived longest were the ones where a
first pattern seemed to work and nobody read the excluded pool. The wins came from reading
actual messages — 146 same-event intros worded differently, the "Sense of Control" frequency
count, the resource-vs-quiz confusions. The codebase says this to itself repeatedly; it earns
restating.
