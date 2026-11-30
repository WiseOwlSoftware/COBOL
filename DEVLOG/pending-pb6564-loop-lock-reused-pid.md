## PB6564: the loop lock tells a reused PID from its supervisor

After a CLI exit the orchestrator refused to restart: its lock named PID 34788, which Windows had handed to a new bash.
The lock is now held only while its PID is alive and that process started no later than the lock's `started_at`. One
rule serves the three readers: `LoopLock.psm1` for `orchestrate.ps1` and `stop.ps1`, and `coord.lock_held` for the
session probe and enqueue. `test_orchestrate_stop.ps1` takes over a reused-PID lock, and `coord.py --self-test` reads
one as stopped.
