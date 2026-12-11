# PB6967 ruling: 1985-GR-VII.1.3.5-3, a second OPEN after a failed OPEN (35) meets the closed state, not a permanent error still in effect

**Verdict: CONFORMS. No code change.** The plain reading (nothing was invoked between the 35 and the second OPEN, so the
condition is still in effect) is defeated by the standard's own text, two ways.

1. The technique is the implementor's to define. §1985:VII.1.3.5 GR3 says the condition "remains in effect for all subsequent
   input-output operations on the file unless" an implementor-defined technique is invoked, and the implementor-defined list
   carries it as item 44 ("The permanent error condition remains in effect for all subsequent input-output operations on the
   file unless an implementor-defined technique is invoked to correct the permanent error condition"). What the technique is,
   and what invokes it, is therefore the implementation's to say, and `docs/conformance/7/DOC-A.1-105.md` says it: CLOSE, and
   for a failed OPEN the closed state the statement leaves, which is already the corrected state.
2. No program-invoked technique could exist for a failed OPEN otherwise. Probe, `--std 85` on this build
   (`E:/COBOL-coord/scratch/finish-1985-adjudications/runs/open2-002`): OPEN INPUT F1 of a missing file 35; CLOSE F1 42; the
   file is then made through F2; OPEN INPUT F1 00; READ F1 00. The status list gives 42 to a CLOSE of a file that is not open,
   so the program has no verb with which to "invoke" a technique on a file whose OPEN failed. If the condition lasted until a
   technique ran, no COBOL-85 program could OPEN a file again after a 35 (the retry after creating the missing file, the
   commonest recovery), and the status 35, 37 and 39 families would end the file for the run. GR3 describes an error "that
   precluded further processing of the file"; a failed OPEN never began processing it.

**Refutation reasoning (written for the review lane to attack).**
- Strongest attack: "unless an implementor-defined technique is invoked" needs an invocation, and a re-OPEN is the very
  operation that failed, not a correction. Reply: the implementor defines what the technique is, and DOC-A.1-105 defines it,
  so an OPEN that finds the connector closed finds the corrected state. If the attack held, its consequence (point 2) is that
  the standard demands a state no program can leave.
- Second attack: the 47 on a READ after the failed OPEN shows something is "in effect". Reply: 47 is the not-open status the
  list gives a READ on a file not opened for input; where more than one value applies "the implementor determines which"
  (§1985:VII.1.3.5), and the next successful OPEN clears it exactly as it would before the failed OPEN. It latches nothing.
- Third attack: rule 1's precedence (GnuCOBOL, IBM) was not consulted. Reply: the text leaves the technique to the
  implementor (item 44), so this is latitude already settled by the recorded determination, not an open ISO question; no
  GnuCOBOL or IBM behaviour was measured here and none is claimed.
- The open-connector half (a 30 or 34 on an open connector stays in effect for every verb but CLOSE) was probed by the
  re-read's refuter and is pinned by `PermanentErrorInEffectTests`; nothing here changes it.

Citation check run this session: `python scripts/spec/cite.py --check "§1985:VII.1.3.5" "The permanent error condition
remains in effect for all subsequent input-output operations on the file unless"` printed OK (in GR3).
