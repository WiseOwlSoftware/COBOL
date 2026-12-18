      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_1-1
      *> rules: [2002-GR-14.5.12.1.1-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.1 GR1 (Exception conditions). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DECLSTOP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT TF ASSIGN TO "DECLSTF"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  TF.
       01  TREC PIC X(10).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SEC SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON TF.
       D-PARA.
           DISPLAY "IN DECL " FS
           STOP RUN.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       M-PARA.
           OPEN OUTPUT TF
           CLOSE TF
           OPEN INPUT TF
           DISPLAY "BEFORE READ"
           READ TF
           DISPLAY "AFTER READ"
           CLOSE TF
           STOP RUN.
