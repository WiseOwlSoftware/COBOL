      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_18
      *> rules: [2002-GR-14.5.12.1.5-T14.18]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 18 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: Table 14 row 18: EC-FLOW-GLOBAL-GOBACK Fatal,
      *> GOBACK in a global declarative; but GOBACK shall not be
      *> specified in a declarative whose USE has GLOBAL (14.8.17.2
      *> SR1); by scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-FLOW-GLOBAL-GOBACK CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       PROCEDURE DIVISION.
       OUTER-PARA.
           DISPLAY "BEFORE MIDP"
           CALL "MIDP"
           DISPLAY "BACK IN MAINP"
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MIDP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT INFILE ASSIGN TO "GGBTEST.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD INFILE GLOBAL.
       01 IN-REC PIC X(10).
       PROCEDURE DIVISION.
       DECLARATIVES.
       GLOBAL-ERR SECTION.
           USE GLOBAL AFTER STANDARD ERROR PROCEDURE ON INFILE.
       GE-1.
           DISPLAY "IN GLOBAL DECL".
       END DECLARATIVES.
       MID-SECT SECTION.
       MID-PARA.
           CALL "SUBP"
           DISPLAY "AFTER CALL"
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       PROCEDURE DIVISION.
       SUB-PARA.
           DISPLAY "IN SUBP"
           OPEN OUTPUT INFILE
           CLOSE INFILE
           OPEN INPUT INFILE
           READ INFILE
           DISPLAY "AFTER READ"
           CLOSE INFILE
           GOBACK.
       END PROGRAM SUBP.
       END PROGRAM MIDP.
