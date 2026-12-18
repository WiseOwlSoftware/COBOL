      *>--- conformance-case
      *> id: 2002-GR-8_2-T1_7
      *> rules: [2002-GR-8.2-T1.7]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.2 Table 1 row 7 (Language fundamentals). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LCALLW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9(3) VALUE 7.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET LOCALE LC_ALL TO SYSTEM-DEFAULT
           SET LOCALE LC_ALL TO USER-DEFAULT
           DISPLAY "LC_ALL ACCEPTED"
           DISPLAY WS-N
           STOP RUN.
