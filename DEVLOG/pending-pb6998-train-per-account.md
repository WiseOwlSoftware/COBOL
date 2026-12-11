## PB6998: the train lane's state is per account

A train carries only its own account's branches, and its bisection reads that account's READY list, but its cycle, hold and history were one shared state that both accounts' landing drivers stepped. On 2026-12-10 account 2's driver stepped account 1's RED train 20261210T172947Z: its bisection read the members as no longer READY and ended naming nobody, so the same failing tip rode train 20261210T185227Z and spent a second whole-population gate.

`train_lane.lane_dir(cdir, account)` is now `<coord>/train-lane/<account lane>/`; `Effects.account` carries the stepping account (`owner.mine`, the same reading as the READY filter), and every state read and write goes through it; the landing driver's path list reads its own account's cycle. The self-test `case_059` steps the other account's driver over a RED train and finds it changes nothing, then the owner's driver bisects it to its red member.

At landing the live shared state (`<coord>/train-lane/cycle.json`, `hold.json`, `history.jsonl`) moves by hand into the directory of the account that owns the train in flight.
