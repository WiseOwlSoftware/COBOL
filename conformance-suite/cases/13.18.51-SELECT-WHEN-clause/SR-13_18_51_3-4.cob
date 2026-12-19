      *>--- conformance-case
      *> id: SR-13_18_51_3-4
      *> rules: [SR-13.18.51.3-4]
      *> accept: {from: 2023}
      *> requires: [A.4.8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.51.3 SR4 (SELECT WHEN clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SELWHEN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "SELWHEN.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  REC-A SELECT WHEN TYPE-A.
           05  REC-TYPE-A PIC X.
               88  TYPE-A VALUE "A".
           05  A-DATA     PIC X(9).
       01  REC-B SELECT WHEN TYPE-B.
           05  REC-TYPE-B PIC X.
               88  TYPE-B VALUE "B".
           05  B-NUM      PIC 9(4).
           05  B-REST     PIC X(5).
       WORKING-STORAGE SECTION.
       01  B-NUM-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1
           MOVE "A" TO REC-TYPE-A
           MOVE "DATAVALUE" TO A-DATA
           WRITE REC-A
           MOVE "B" TO REC-TYPE-B
           MOVE 1234 TO B-NUM
           MOVE "XXXXX" TO B-REST
           WRITE REC-B
           CLOSE F1
           OPEN INPUT F1
           READ F1
           IF TYPE-A
               DISPLAY "A " A-DATA
           ELSE
               DISPLAY "NOT A"
           END-IF
           READ F1
           IF TYPE-B
               MOVE B-NUM TO B-NUM-E
               DISPLAY "B " B-NUM-E
           ELSE
               DISPLAY "NOT B"
           END-IF
           CLOSE F1
           STOP RUN.
