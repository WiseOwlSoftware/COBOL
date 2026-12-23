      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_29-2
      *> rules: [2002-GR-14.5.12.1.5-T14.29, 2014-DOC-A.1-101,
      *>    2014-GR-14.6.12.1.5-T14.39, 2014-DOC-A.1-91]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 29 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-I-O-IMP CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IOIMPD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "IOIMPD.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X(4).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       IMP-DECL SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O-IMP.
       IMP-PARA.
           DISPLAY "DECL " FUNCTION EXCEPTION-STATUS(1:11) " FS=" FS.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT F
           MOVE "€BCD" TO R
           WRITE R
           DISPLAY "AFTER " FS
           CLOSE F
           STOP RUN.
