## Entry 4531 — 2026-12-08 12:44 PST — PB6935 filed: a child that fails to start waits on a Windows hard-error popup

The owner reported a recurring "PING.EXE cannot be run" popup. The System event log holds five such popups since
2026-11-15: PING.EXE three times and java.exe twice. Each one is 0xc0000142, a loader start failure under gate load;
the most recent came 80 s into a train gate. The harness starts its children with the default error mode, so a failed
start waits on the dialog and looks like a timeout. kb/Work PB6935 holds the evidence and the fix shape (SetErrorMode in
the test host and the gate driver, 0xc0000142 classified as a launch failure).

