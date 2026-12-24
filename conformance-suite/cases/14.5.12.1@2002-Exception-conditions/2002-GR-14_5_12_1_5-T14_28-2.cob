      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_28-2
      *> rules: [2002-GR-14.5.12.1.5-T14.28, 2014-GR-14.6.12.1.5-T14.38]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-24, 2014-A.4.6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 28 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-I-O-FILE-SHARING CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SHRDRAFT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "SHRFILE"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH NO OTHER
               FILE STATUS IS FS1.
           SELECT F2 ASSIGN TO "SHRFILE"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS2.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(5).
       FD  F2.
       01  R2 PIC X(5).
       WORKING-STORAGE SECTION.
       01  FS1 PIC XX VALUE SPACES.
       01  FS2 PIC XX VALUE SPACES.
       PROCEDURE DIVISION.
       DECLARATIVES.
       SHR-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O-FILE-SHARING.
       SHR-ERR-PARA.
           DISPLAY "DECL " FUNCTION EXCEPTION-STATUS(1:19).
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT F1
           DISPLAY "F1 " FS1
           OPEN INPUT F2
           DISPLAY "F2 " FS2
           DISPLAY "CONTINUED"
           CLOSE F1
           STOP RUN.
