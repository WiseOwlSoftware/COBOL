      *>--- conformance-case
      *> id: 2002-SR-8_3_1_1-1-legal
      *> rules: [2002-SR-8.3.1.1-1, 2014-SR-8.3.1.1-1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.3.1.1 SR1 (Character-strings). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2014:8.3.1.1 SR1 is the same rule over another list of words
      *> (§2014:8.9); ADD-VALUE, MOVE-TOTAL and MOVE-TOTAL-E stand in
      *> neither list.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RSVWD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ADD-VALUE   PIC 99 VALUE 5.
       01 MOVE-TOTAL  PIC 99 VALUE 0.
       01  MOVE-TOTAL-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           ADD ADD-VALUE TO MOVE-TOTAL.
           ADD ADD-VALUE TO MOVE-TOTAL.
           MOVE MOVE-TOTAL TO MOVE-TOTAL-E
           DISPLAY MOVE-TOTAL-E.
           STOP RUN.
