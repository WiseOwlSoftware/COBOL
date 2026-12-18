      *>--- conformance-case
      *> id: 2002-GR-8_2_1-T1
      *> rules: [2002-GR-8.2.1-T1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.2.1 Table 1 (Locales). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. UNDECIDED: the
      *> confirmation pass asked whether the text decides the outcome:
      *> Which values do currency_symbol, mon_decimal_point, d_fmt, etc.
      *> hold in the USER-DEFAULT or SYSTEM-DEFAULT locale? Without
      *> them, what DISPLAYed output could Table 1 determine? Placed
      *> from the audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCMON.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-FLAG PIC X(2) VALUE "NO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET LOCALE LC_MONETARY TO USER-DEFAULT
           SET LOCALE LC_TIME TO SYSTEM-DEFAULT
           MOVE "OK" TO WS-FLAG
           DISPLAY "LOCALE SET " WS-FLAG
           STOP RUN.
