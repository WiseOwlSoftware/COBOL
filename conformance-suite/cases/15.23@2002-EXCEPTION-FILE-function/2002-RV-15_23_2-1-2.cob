      *>--- conformance-case
      *> id: 2002-RV-15_23_2-1-2
      *> rules: [2002-RV-15.23.2-1, 2014-RV-15.25.2-1,
      *>    2014-GR-14.6.12.1-p2, 2002-GR-9.1.12-p1, 2014-GR-9.1.12-p1,
      *>    2002-RV-15.24.2-1, 2014-RV-15.26.2-1, 2002-RV-15.23-p1, 2014-RV-15.25-p1, 2002-RV-15.24-p1]
      *> accept: [2002, 2014]
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2002:15.23.2 RV1 (EXCEPTION-FILE function). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2002:15.24.2 RV1 a) and §2014:15.26.2 RV1 a): after the size
      *> error, which is no EC-I-O condition, EXCEPTION-FILE-N is two
      *> national zeros. DISPLAY-OF takes a national argument alone.
       >>TURN EC-I-O CHECKING ON
       >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXF2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT My-File ASSIGN TO "EXF2.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  My-File.
       01  MY-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  SMALL PIC 9 VALUE 9.
       01  LEN PIC Z9.
       01  NX PIC X(12).
       PROCEDURE DIVISION.
       DECLARATIVES.
       IO-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON My-File.
       IO-ERR-PARA.
           DISPLAY "IO".
       SZ-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE-TRUNCATION.
       SZ-ERR-PARA.
           DISPLAY "SZ"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT My-File
           CLOSE My-File
           OPEN INPUT My-File
           READ My-File
           DISPLAY "[" FUNCTION EXCEPTION-FILE "]"
           MOVE FUNCTION LENGTH(FUNCTION EXCEPTION-FILE) TO LEN
           DISPLAY LEN
           CLOSE My-File
           ADD 1 TO SMALL
           DISPLAY "[" FUNCTION EXCEPTION-FILE "]"
           MOVE FUNCTION LENGTH(FUNCTION EXCEPTION-FILE) TO LEN
           DISPLAY LEN
           MOVE FUNCTION DISPLAY-OF(FUNCTION EXCEPTION-FILE-N) TO NX
           DISPLAY "[" NX "]"
           MOVE FUNCTION LENGTH(FUNCTION EXCEPTION-FILE-N) TO LEN
           DISPLAY LEN
           STOP RUN.
