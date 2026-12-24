      *>--- conformance-case
      *> id: 2002-SR-8_10-T1_28
      *> rules: [2002-SR-8.10-T1.28, 2014-SR-8.10-T1.37]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.8]
      *> source-format: fixed
      *>---
      *> §2002:8.10 Table 1 row 28 (Language fundamentals). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LCMSG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  LC_MESSAGES PIC X(2) VALUE "OK".
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET LOCALE LC_MESSAGES TO USER-DEFAULT
           DISPLAY LC_MESSAGES
           STOP RUN.
