      *>--- conformance-case
      *> id: suite02-debugging-removed-flagged
      *> rules: [1985-FMT-XV.3.2.2]
      *> flag: {kind: syntax, at: [2002]}
      *> control: suite02-debugging-removed-control
      *> constructs: [use-for-debugging-removed-2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §1985:XV.1.1 p3: "The Debug module is an obsolete element in
      *> Standard COBOL because it is to be deleted from the next
      *> revision of Standard COBOL."
      *> §2002:F.1 item 1: "The following features that were
      *> classified as obsolete in the previous COBOL standard, have
      *> been removed from this International Standard". The line
      *> whose sequence number area reads << writes the USE FOR
      *> DEBUGGING declarative, the one violation at 2002; it is legal
      *> at 85, where the same program is the 85 test of that rule.
      *> Its control suite02-debugging-removed-control is the program
      *> without it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TW2DBG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WATCHED PIC X VALUE SPACE.
       PROCEDURE DIVISION.
       DECLARATIVES.
       DBG-SECT SECTION.
<<         USE FOR DEBUGGING ON WATCHED.
       DBG-PARA.
           DISPLAY "DEBUG".
       END DECLARATIVES.
       MAIN SECTION.
       P0.
           MOVE "X" TO WATCHED.
           DISPLAY "MAIN".
           STOP RUN.
