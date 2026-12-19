      *>--- conformance-case
      *> id: 2002-SR-8_3_1_1-1-legal
      *> rules: [2002-SR-8.3.1.1-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.1 SR1 (Character-strings). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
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
