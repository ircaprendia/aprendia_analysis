# Cluster persistence — design note

*Drafted 2026-09-03. **Not implemented.** Prompted by the phase-2 refresh finding that the pilot power-user rate moved from a published 36% to 47.9% on an unchanged population of 645 contacts — pure reclassification, not new data. The run guide already warned of this; the warning has now materialised in published figures.*

---

## The problem, stated precisely

The clustering is re-fit on each pipeline run. Three consequences follow, and they are usually confused with each other.

**1. Contacts move because the model moved.** Centroids shift when the fit is re-run, so a contact can change cluster without its own behaviour changing at all. Week-to-week movement in any cluster-disaggregated figure is therefore uninterpretable: it mixes real behavioural change with reassignment noise, in unknown proportions.

**2. There is no history.** Nothing records what a contact was labelled on any past date. When a published figure fails to reproduce, we cannot establish whether the population changed, the definition changed, or the labels moved. That is exactly the position the 2026-09-03 refresh found itself in.

**3. The recipe is not persisted.** Briefing #3's 35-feature clustering recipe is lost — the phase-2 registry agent had to substitute seven features to attempt Q-021. A model whose inputs cannot be reconstructed cannot be re-fit even deliberately.

## The fix is two things, not one

A dated assignment table alone gives a faithful audit trail **of a moving target**. It would let us say what a contact was labelled on 6 May, while most of the movement since remained artefact. Both halves are needed.

### Half one — freeze the model

Fit once. Persist the fitted object together with everything needed to apply it: centroids, scaling and centring parameters, and the full feature recipe. On subsequent runs, **predict onto the frozen model rather than re-fitting.**

New contacts are assigned to existing clusters. Existing contacts move only when their own features move. Week-to-week change then means something.

Suggested location: `models/nigeria_cluster_model_v1.rds`, holding the fit, the recipe, the scaling parameters, and a `model_version` string.

Re-fitting becomes a **deliberate, versioned event** rather than a side effect of running the pipeline — a decision someone makes, records, and bumps a version for.

### Half two — the dated assignment log

Append-only, long format, one row per contact per assignment event:

| column | purpose |
|---|---|
| `contact_id` | the Telerivet id (per the 2026-07-03 fix, used directly — never a row-number reassignment) |
| `cluster_label` | the assigned label |
| `model_version` | which frozen model produced it |
| `assigned_at` | timestamp of the assignment run |

Suggested location: `data/nigeria/cluster_assignments.csv`.

Append, never overwrite. A contact that has not moved does not need a new row every run — write on first assignment and on change only, or the file grows without carrying information.

This is what makes a published figure auditable: given a date, the labels in force on that date can be reconstructed exactly.

## Two details that bite

**Label permutation.** When a re-fit does happen, the new cluster indices will not correspond to the old ones — cluster 1 may become cluster 2 with no warning. Mapping must be by centroid proximity to the previous model, not by index order. Without this, "power user" silently swaps meaning between versions and every historical comparison inverts.

**Self-contamination on re-read.** `.claude/CLAUDE.md` already flags this: cluster output columns (`cluster`, `cluster_group`, `cluster_label`) survive on disk and reappear when `contacts_data.csv` is re-read. If `clustering_exclude_vars` in `config/nigeria_config.R` does not cover all of them, a re-fit trains partly on its own previous output. Check this before any re-fit, not after.

## What this does not fix

It does not recover the past. Figures published before the freeze remain unauditable, because the labels that produced them were never recorded. The 36%-versus-47.9% discrepancy cannot be resolved retrospectively — only prevented from recurring.

It also does not make the two-cluster model correct. Whether k=2 is the right structure is a separate question, addressed in `analysis/personas/` and the September persona-mapping pilot. Persistence makes the answer stable and traceable; it does not make it right.

## Why it matters beyond tidiness

Every cluster-disaggregated figure the team has published — the cohort gap, the typology drop, the persona splits in the deck — is stated against a label set that no longer exists and cannot be reconstructed. The direction of the cohort gap survived the refresh; its magnitude fell by an order of magnitude, from thirty-six-fold to under four-fold.

Until assignments are pinned, the same will be true of anything published next.

## A second, previously invisible source of instability: cohort is not the same axis as bot era

Found 2026-09-09, while investigating why a batch of validation reads flagged `contacts_data.csv` as "stale" for several Pilot contacts. It wasn't stale — `04_cluster.R`'s `cap_contacts_to_weeks()` deliberately truncates cumulative features to `scale_up_max_weeks` (currently 35 weeks) so that longer-tenured Pilot contacts aren't favoured over Scale-up contacts by having simply accumulated more activity. That's working as designed. But it exposed a second, more consequential problem while looking for the first.

**The cohort model (Pilot / Scale-up, split by enrollment date) is not the axis that actually matters, and it never was checked against the one that does.** Over the life of this dataset there have been at least four distinct bot-version eras (pre-November 2025, the `given_options`/`select_course` era through April/May 2026, the three-pathway v3 era from May–August 2026, and v4 from 31 August 2026), each with materially different menus, course structures, and even which detectors could see anything at all. These eras cut across the Pilot/Scale-up split, not along it: a Pilot contact's capped 35-week window can span two or three eras; a newly-joined Scale-up contact's equivalent window sits entirely inside one. Clustering on message counts, session counts, and interaction ratios inside a window that isn't era-homogeneous risks measuring "which product you happened to experience" as much as "how engaged you are" — a confound the tier-A restriction (Phase 1, 2026-09-08) did not and could not catch, since it operates on *which columns* are used, not on whether the *population being compared* is measuring the same thing across contacts.

**This is a sharper, evidenced version of the instability question this whole document exists to address, and it should be resolved before, not after, the model gets frozen.** Freezing a persistent model on top of a cohort structure that's missing its most important dimension just entrenches the wrong grouping permanently, rather than leaving it to keep drifting.

Two directions, not yet decided between:
1. **Add bot-era as an explicit stratification dimension**, alongside or instead of Pilot/Scale-up — cluster within era, or at minimum carry era alongside the cluster label so "power user in the v2 era" and "power user in v4" aren't silently collapsed into the same category.
2. **Reconsider what the week-cap should normalize for.** Capping at a fixed tenure length makes sense if the only concern is raw calendar time. If version era matters more than tenure, the right comparability fix might cap relative to each contact's own era boundaries instead of one global week count.

## A related, smaller fix: contacts_data needs to stop being ambiguous about which one it is

The same investigation found that `contacts_data.csv` currently means two different things depending on when you read it in the pipeline: the uncapped, true-history version `03_classify.R` writes, and the capped, clustering-comparable version `04_cluster.R` overwrites it with. There is no way to tell which one is on disk without knowing the mechanism, and today that ambiguity was mistaken for a pipeline bug by four independent validation reads before it was checked. Fix: write the capped version under its own name (eg `contacts_data_clustering.csv`) and leave `contacts_data.csv` as the uncapped, true-history table — so a reader asking "what actually happened to this contact" and a clustering run asking "how does this contact compare, tenure-adjusted" are never accidentally answered by the same file.

## Status

Not started. Sequenced after the qual/quant synthesis, alongside the deferred dashboard fixes in `docs/dashboard_redesign_plan.md` — the two are related, since the dashboard is where cluster-disaggregated figures are most visible. The bot-era question above should be resolved as part of this work, not as a separate follow-on — freezing a model before settling it would need to be redone.
