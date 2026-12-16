      *>--- conformance-case
      *> id: suite02-memory-size-removed-flagged
      *> rules: [1985-FMT-VI.4.4.2]
      *> flag: {kind: syntax, at: [2002]}
      *> control: suite02-memory-size-removed-control
      *> constructs: [memory-size-removed-2002]
      *> source-format: fixed
      *>---
      *> §1985:VI.4.4.1 p1: "The OBJECT-COMPUTER paragraph provides a
      *> means of describing the computer on which the program is to
      *> be executed. The MEMORY SIZE clause is an obsolete element in
      *> Standard COBOL because"
      *> §2002:F.1 item 1: "The following features that were
      *> classified as obsolete in the previous COBOL standard, have
      *> been removed from this International Standard". The line
      *> whose sequence number area reads << writes the MEMORY SIZE
      *> clause, the one violation at 2002; it is legal at 85, where
      *> the same program is the 85 test of that rule. Its control
      *> suite02-memory-size-removed-control is the program without
      *> it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TW2MEM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER.
<<     OBJECT-COMPUTER. SUITE-COMPUTER MEMORY SIZE 64 WORDS.
       PROCEDURE DIVISION.
       P0.
           DISPLAY "HERE".
           STOP RUN.
