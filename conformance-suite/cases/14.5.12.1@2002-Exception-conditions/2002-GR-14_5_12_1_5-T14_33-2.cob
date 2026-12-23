      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_33-2
      *> rules: [2002-GR-14.5.12.1.5-T14.33, 2014-GR-14.6.12.1.5-T14.43]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 33 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-I-O-PERMANENT-ERROR CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECPERMD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT INFILE ASSIGN TO "NOSUCHF1.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD INFILE.
       01 IN-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       PE-DECL SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O-PERMANENT-ERROR.
       PE-PARA.
           DISPLAY "DECL " FUNCTION EXCEPTION-STATUS(1:22) " " FS.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN INPUT INFILE
           DISPLAY "AFTER"
           STOP RUN.
