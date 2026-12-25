      *>--- conformance-case
      *> id: suite23-pop-all-inside-a-clause
      *> rules: [SR-7.3.20.3-3]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: suite23_push_all_and_pop_all_between_two_clauses
      *> source-format: fixed
      *>---
      *> §2023:7.3.20.3 SR3: "If ALL is specified, the POP directive
      *> shall be specified only in a compilation unit, between clauses
      *> in divisions other than the procedure division, and between
      *> statements in the procedure division."
      *> The marked directive stands inside a PICTURE clause, between
      *> the word PIC and the character-string.
      *> Fails if the line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PPCLAUSE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-A PIC X(3)
       >>PUSH ALL
           VALUE "ONE".
       01 W-B PIC
<<     >>POP ALL
           X(3) VALUE "TWO".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY W-A W-B
           STOP RUN.
