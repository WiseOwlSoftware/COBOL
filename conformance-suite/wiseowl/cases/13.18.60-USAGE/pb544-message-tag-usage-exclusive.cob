*>--- conformance-case
*> id: pb544-message-tag-usage-exclusive
*> rules: [SR-13.18.60.3-21]
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB544 — §2023:13.18.60.3 syntax rule 21: "If MESSAGE-TAG is specified, no other usage clauses
      *> shall be specified in the data description entry."
      *> The rule is asked of the entry's list of USAGE clauses, so it holds whichever order they are written in. It
      *> begins with the usage, in COBOL-2023; below that the edition gate refuses the word and the rule has no
      *> subject (pb544-message-tag-beside-usage-gated).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB544EX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  M USAGE MESSAGE-TAG USAGE DISPLAY PIC X(3).
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
