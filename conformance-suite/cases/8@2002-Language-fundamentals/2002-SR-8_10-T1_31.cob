      *>--- conformance-case
      *> id: 2002-SR-8_10-T1_31
      *> rules: [2002-SR-8.10-T1.31]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.10 Table 1 row 31 (Language fundamentals). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LCTIME1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-NUM   PIC 9(4) VALUE 1234.
       01  WS-ED    PIC Z,ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET LOCALE LC-TIME TO USER-DEFAULT
           DISPLAY "LC-TIME SET USER-DEFAULT"
           SET LOCALE LC-TIME TO SYSTEM-DEFAULT
           DISPLAY "LC-TIME SET SYSTEM-DEFAULT"
           MOVE WS-NUM TO WS-ED
           DISPLAY WS-ED
           STOP RUN.
