## 2026-11-28 - the reviewer model is the largest per-fix cost (adds item 5)

Owner's /usage at 2026-11-28 ~09:00 PST (account 2, last 24 h, sessions on this computer): **subagent
`cobol-reviewer` 72 % of usage, `cobol-implementer` 7 %, `cobol-clerk` 2 %**; "772 agents ran". The R2 review
workflow (`.claude/skills/workstream/templates/wf_r2_review.js`, rendered by `r2_collect.py --launch`) runs every finder, completeness pass, null examiner and three lens
skeptics per finding as `agentType: 'cobol-reviewer'`, and `.claude/agents/cobol-reviewer.md` pins `model: opus`,
while `cobol-implementer.md` is `model: sonnet`. The seven R2 batches of 2026-11-27 (~770 agents) were therefore
almost all Opus, and finding the defects cost about ten times what fixing them did.

**Decision (adds item 5 to PB6357):** the R2 launch selects the model per role, not per agent file: finders,
completeness passes and lens skeptics run on Sonnet; Opus only for a verdict that needs spec judgment (a refuter
on a finding the skeptics split on, an adjudication). The branch reviewer of a train stays on the reviewer agent's
model. `r2_cost.py --measure` records tokens per upheld finding per model, and batch 2a is run as the A/B: half its
pairs on the new mix, half as before, compared on upheld-finding count and refutation rate before the mix becomes
the default.
