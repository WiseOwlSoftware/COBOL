      *>--- conformance-case
      *> id: SR-13_18_40_3-21
      *> rules: [SR-13.18.40.3-21]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.40.3 SR21 (PICTURE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:13.18.40.3 SR21) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ZSTAR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC ZZZ9.
       01 B PIC ***9.
       01 C PIC ZZZZ.
       01 D PIC ****.
       PROCEDURE DIVISION.
           MOVE 42 TO A
           MOVE 42 TO B
           MOVE 0 TO C
           MOVE 0 TO D
           DISPLAY "[" A "]"
           DISPLAY "[" B "]"
           DISPLAY "[" C "]"
           DISPLAY "[" D "]"
           STOP RUN.
