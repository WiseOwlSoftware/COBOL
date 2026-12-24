      *>--- conformance-case
      *> id: 2014-GR-14_6_12_1_5-T14_41
      *> rules: [2014-GR-14.6.12.1.5-T14.41, 2014-GR-14.9.45.3-12]
      *> accept: [2014]
      *> requires: [2014-A.4.10]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.6.12.1.5 Table 14 row 41 (Exception conditions). An
      *> output test: the program must translate and run at 2014 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014
      *> repair-r2 by scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-I-O-LINAGE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LINEXC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "LINOUT"
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD PRT LINAGE IS PG-LEN LINES.
       01 PRT-REC PIC X(20).
       WORKING-STORAGE SECTION.
       01 PG-LEN PIC 9(2) VALUE 0.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O-LINAGE.
       H-P.
           DISPLAY "DECL " FUNCTION EXCEPTION-STATUS.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           DISPLAY "BEFORE OPEN"
           OPEN OUTPUT PRT
           DISPLAY "AFTER OPEN"
           CLOSE PRT
           STOP RUN.
