      *>--- conformance-case
      *> id: 2002-GR-13_16_49_3-4
      *> rules: [2002-GR-13.16.49.3-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.49.3 GR4 (SELECT WHEN clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SWTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUT-FILE ASSIGN TO "SWTEST.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS OUT-STAT.
           SELECT IN-FILE ASSIGN TO "SWTEST.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS IN-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  OUT-FILE.
       01  OUT-REC PIC X(10).
       FD  IN-FILE.
       01  REC-A SELECT WHEN IS-A.
           05  REC-TYPE PIC X.
               88  IS-A VALUE "A".
               88  IS-B VALUE "B".
           05  A-DATA PIC X(9).
       01  REC-B SELECT WHEN IS-B.
           05  FILLER PIC X.
           05  B-DATA PIC X(9).
       WORKING-STORAGE SECTION.
       01  OUT-STAT PIC XX.
       01  IN-STAT PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       IN-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON IN-FILE.
       IN-ERR-PARA.
           CONTINUE.
       END DECLARATIVES.
       MAIN-SECTION SECTION.
       MAIN-PARA.
           OPEN OUTPUT OUT-FILE
           MOVE "AFIRSTREC" TO OUT-REC
           WRITE OUT-REC
           MOVE "CNOMATCH " TO OUT-REC
           WRITE OUT-REC
           CLOSE OUT-FILE
           OPEN INPUT IN-FILE
           READ IN-FILE
           DISPLAY "READ1 " IN-STAT " " A-DATA
           READ IN-FILE
           IF IN-STAT (1:1) = "0"
               DISPLAY "READ2 SUCCESSFUL"
           ELSE
               DISPLAY "READ2 UNSUCCESSFUL"
           END-IF
           CLOSE IN-FILE
           STOP RUN.
