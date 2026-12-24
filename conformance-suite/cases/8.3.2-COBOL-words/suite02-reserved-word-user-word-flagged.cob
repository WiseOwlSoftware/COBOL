      *>--- conformance-case
      *> id: suite02-reserved-word-user-word-flagged
      *> rules: [SR-8.3.2.1-1]
      *> flag: {kind: syntax, at: [2002]}
      *> control: suite02-reserved-word-user-word-control
      *> requires: [A.4.7]
      *> source-format: fixed
      *>---
      *> §1985:IV.8 p1: "The following is a list of COBOL reserved
      *> words for the seven required modules and the five optional
      *> modules."
      *> §2002:F.1 item 6: "The following reserved words have been
      *> added"
      *> §2002:8.3.1.1.3 p1: "Reserved words shall not be used as
      *> system-names or user-defined words."
      *> The line whose sequence number area reads << writes UNLOCK, a
      *> word 2002 reserves and 1985 does not, as a data-name, the one
      *> violation at 2002; it is legal at 85, where the same program
      *> is the 85 test of that rule. Its control suite02-reserved-
      *> word-user-word-control is the program with a data-name that is
      *> no reserved word at either edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TW2RSV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  UNLOCK PIC X.
       PROCEDURE DIVISION.
       P0.
           DISPLAY "MAIN".
           STOP RUN.
