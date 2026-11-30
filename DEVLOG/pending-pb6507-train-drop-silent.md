## kb/Work: file PB6507, a train whose every member conflicts with main fails silently and waits for ever

The train lane failed twice on `worktree-wf_e315fb24-39e-1` with "no member merged: nothing to build" (trains
20261130T061855Z and 20261130T085810Z). The cause was an add/add conflict on kb/Work PB6500 and PB6501, both filed on
main by #2182. `train.build` drops the reason and nothing hands the member to a finisher, so the lane would re-plan it
every 60 minutes for ever. The operator merged main into the branch by hand (`0adcb11534`). PB6507 records the
mechanism and the fix shape.
