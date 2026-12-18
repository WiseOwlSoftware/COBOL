      *>--- conformance-case
      *> id: 2002-SR-13_14_2-17
      *> rules: [2002-SR-13.14.2-17]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.14.2 SR17 (Data description entry). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SIGNNOLOC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-LEAD.
           05  N-LEAD  PIC S9(3) SIGN IS LEADING SEPARATE CHARACTER.
       01  X-LEAD REDEFINES W-LEAD PIC X(4).
       01  W-TRAIL.
           05  N-TRAIL PIC S9(3) SIGN IS TRAILING SEPARATE CHARACTER.
       01  X-TRAIL REDEFINES W-TRAIL PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE -12 TO N-LEAD
           MOVE 345 TO N-TRAIL
           DISPLAY X-LEAD
           DISPLAY X-TRAIL
           STOP RUN.
