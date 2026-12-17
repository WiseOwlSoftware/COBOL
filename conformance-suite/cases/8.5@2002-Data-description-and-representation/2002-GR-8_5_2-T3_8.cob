      *>--- conformance-case
      *> id: 2002-GR-8_5_2-T3_8
      *> rules: [2002-GR-8.5.2-T3.8]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.2 Table 3 row 8 (Data description and
      *> representation). An output test: the program must translate and
      *> run at 2002 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from the confirmation pass's
      *> redraft (WEAK original) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PTRCLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 DP USAGE POINTER.
       01 PP USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
           SET DP TO NULL
           SET PP TO NULL
           IF DP = NULL
               DISPLAY "DATA-POINTER NULL"
           END-IF
           IF PP = NULL
               DISPLAY "PROGRAM-POINTER NULL"
           END-IF
           STOP RUN.
