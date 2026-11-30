## Entry 4162 — 2026-11-29 22:08 PST — Notes PB6502, PB6503 and PB6504 filed from the leads of merged trains

Three kb/Work defects, no code. PB6502: move `Screen` and the file-entry format table out of `FileControlKeyRules.cs`, blocked by 15 stored 1985 code reads (PB6474's continuation). PB6503: hypothesis that `SocketTransport.AcceptLoopAsync` is not re-armed as PB6486 re-armed link reads; no dump yet, no harm flag. PB6504: the PB6488 ratchet regex counts every two-argument `Cite`/`CiteRule`, including `EcRaiseSite.Cite`, so its baseline cannot reach zero. Each file:line was re-verified at main 5da5c99773; PB6504's lead cited line 22 for the regex, which is line 21.

