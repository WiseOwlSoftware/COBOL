# PB7081 — not started in wave 20262477 group A

Wave 20262477 group A stopped at its turn budget before this note. The landing driver now reads a train's journal
(`landing_driver.paths` through `train_lane.open_train`), so the observer of section 9.2 reads the open train the same
way; a bounce becomes a lane-journal event (`train_state.lane_event`), which `lane_health.py` adds to its line.
