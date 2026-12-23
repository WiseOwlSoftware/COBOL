      *>--- conformance-case
      *> id: 2002-FMT-13_9_1-2
      *> rules: [2002-FMT-13.9.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.9.1 (Constant entry). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONSTTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ANSWER-X PIC XX.
       01 GREETING CONSTANT AS "HELLO".
       01 ANSWER CONSTANT AS 42.
       PROCEDURE DIVISION.
           DISPLAY GREETING
           MOVE ANSWER TO ANSWER-X
           DISPLAY ANSWER-X
           STOP RUN.
