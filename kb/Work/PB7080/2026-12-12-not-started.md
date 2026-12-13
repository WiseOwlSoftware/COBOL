# PB7080 — not started in wave 20262477 group A: two more replay cases it must carry

Wave 20262477 group A stopped at its turn budget before this note. Its coordinator added two replay cases beside the
a8a2e744f9 abandon of the postmortem's section 7:

- **A group's agent is bound by registration, never by its prompt's wording.** Wave 20262477's three groups were
  dispatched by hand with prompts that name no `msg-w<wave>-<letter>.txt` spec, so `agent_evidence.group_agents`
  (which binds by SPEC_NAME in a transcript's first line) bound no agent, and `progress.py` posted "NOT STARTED
  w20262477a/b/c ... release it" at 12:34 while all three worked. The job registry binds an agent to its group when the
  job is registered; a group whose agent is alive never reads NOT STARTED and is never released, however its prompt
  is worded. Replay: three live agents whose first lines name no spec; expect no NOT STARTED and no release.
- The train lane's `TrainError` and journal (PB7066) are what a job that supervises a train reads; a job's report head
  is written by the lane from the journal's `finished` or `located` event.
