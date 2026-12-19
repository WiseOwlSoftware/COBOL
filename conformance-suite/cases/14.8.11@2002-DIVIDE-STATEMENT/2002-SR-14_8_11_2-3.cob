      *>--- conformance-case
      *> id: 2002-SR-14_8_11_2-3
      *> rules: [2002-SR-14.8.11.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.11.2 SR3 (DIVIDE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DIVLIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Q PIC 99.
       01 R PIC 99.
       01  Q-E PIC Z9.
       01  R-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DIVIDE 4 INTO 20 GIVING Q
           MOVE Q TO Q-E
           DISPLAY Q-E
           DIVIDE 36 BY 4 GIVING Q
           MOVE Q TO Q-E
           DISPLAY Q-E
           DIVIDE 4 INTO 23 GIVING Q REMAINDER R
           MOVE Q TO Q-E
           DISPLAY Q-E
           MOVE R TO R-E
           DISPLAY R-E
           STOP RUN.
