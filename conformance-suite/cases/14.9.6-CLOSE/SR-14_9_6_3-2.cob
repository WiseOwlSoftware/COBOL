      *>--- conformance-case
      *> id: SR-14_9_6_3-2
      *> rules: [SR-14.9.6.3-2, 2014-SR-14.9.6.2-2,
      *>    DOC-A.3-28]
      *> accept: {from: 2014}
      *> requires: [A.3-28]
      *> source-format: fixed
      *>---
      *> §2023:14.9.6.3 SR2 (CLOSE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLOSEUNT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "CLOSEUNT.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC PIC X(6).
       WORKING-STORAGE SECTION.
       01  WS-FS PIC XX.
       PROCEDURE DIVISION.
           OPEN OUTPUT F
           MOVE "FIRST" TO F-REC
           WRITE F-REC
           CLOSE F UNIT
           IF WS-FS(1:1) = "0"
               DISPLAY "CLOSE UNIT OK"
           END-IF
           MOVE "SECOND" TO F-REC
           WRITE F-REC
           IF WS-FS = "00"
               DISPLAY "WRITE AFTER UNIT OK"
           END-IF
           CLOSE F REEL
           IF WS-FS(1:1) = "0"
               DISPLAY "CLOSE REEL OK"
           END-IF
           MOVE "THIRD" TO F-REC
           WRITE F-REC
           IF WS-FS = "00"
               DISPLAY "WRITE AFTER REEL OK"
           END-IF
           CLOSE F
           OPEN INPUT F
           READ F
           DISPLAY FUNCTION TRIM(F-REC)
           READ F
           DISPLAY FUNCTION TRIM(F-REC)
           READ F
           DISPLAY FUNCTION TRIM(F-REC)
           CLOSE F
           STOP RUN.
