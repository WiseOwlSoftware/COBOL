      *>--- conformance-case
      *> id: 2002-RV-15_23-p1
      *> rules: [2002-RV-15.23-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.23 p1 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-I-O CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXFILE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT MYFILE ASSIGN TO "MYFILE.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD  MYFILE.
       01  MY-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-FS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       IO-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON MYFILE.
       IO-ERR-PARA.
           DISPLAY FUNCTION EXCEPTION-FILE (1:2)
           DISPLAY FUNCTION EXCEPTION-FILE (3:6).
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           READ MYFILE
           DISPLAY WS-FS
           DISPLAY "DONE"
           STOP RUN.
