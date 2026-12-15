      *>--- conformance-case
      *> id: suite02-alter-removed-flagged
      *> rules: [1985-FMT-VI.6.7.2]
      *> flag: {kind: syntax, at: [2002]}
      *> control: suite02-alter-removed-control
      *> constructs: [alter-removed-2002]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.7.4 GR1: "Execution of the ALTER statement
      *> modifies the GO TO statement in the paragraph named
      *> procedure-name-1 so that subsequent executions of the
      *> modified GO TO statement cause transfer of control to"
      *> §2002:F.1 item 1: "The following features that were
      *> classified as obsolete in the previous COBOL standard, have
      *> been removed from this International Standard". The line
      *> whose sequence number area reads << writes the ALTER
      *> statement, the one violation at 2002; it is legal at 85,
      *> where the same program is the 85 test of that rule. Its
      *> control suite02-alter-removed-control is the program without
      *> it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TW2ALT.
       PROCEDURE DIVISION.
       P0.
<<         ALTER P1 TO PROCEED TO P3.
       P1.
           GO TO P2.
       P2.
           DISPLAY "NOT ALTERED".
           STOP RUN.
       P3.
           DISPLAY "ALTERED".
           STOP RUN.
