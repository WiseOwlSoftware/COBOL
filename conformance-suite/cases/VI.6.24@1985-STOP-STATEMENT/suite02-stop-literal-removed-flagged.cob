      *>--- conformance-case
      *> id: suite02-stop-literal-removed-flagged
      *> rules: [1985-FMT-VI.6.24.2]
      *> flag: {kind: syntax, at: [2002]}
      *> control: suite02-stop-literal-removed-control
      *> constructs: [stop-literal-removed-2002]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.24.4 GR4: "If STOP literal-1 is specified, the
      *> execution of the run unit is suspended and literal-1 is
      *> communicated to the operator. Continuation of the execution
      *> of the run unit begins with"
      *> §2002:F.1 item 1: "The following features that were
      *> classified as obsolete in the previous COBOL standard, have
      *> been removed from this International Standard". The line
      *> whose sequence number area reads << writes the STOP literal
      *> statement, the one violation at 2002; it is legal at 85,
      *> where the same program is the 85 test of that rule. Its
      *> control suite02-stop-literal-removed-control is the program
      *> without it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TW2STL.
       PROCEDURE DIVISION.
       P0.
           DISPLAY "BEFORE".
<<         STOP "HALT".
           DISPLAY "AFTER".
           STOP RUN.
