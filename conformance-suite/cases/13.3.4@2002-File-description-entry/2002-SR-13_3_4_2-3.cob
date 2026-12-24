      *>--- conformance-case
      *> id: 2002-SR-13_3_4_2-3
      *> rules: [2002-SR-13.3.4.2-3, 2014-SR-13.4.4.2-3]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.12]
      *> source-format: fixed
      *>---
      *> §2002:13.3.4.2 SR3 (File description entry). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR3TEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT TFILE ASSIGN TO "SR3DATA"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  TFILE
           RECORD CONTAINS 10 CHARACTERS.
       WORKING-STORAGE SECTION.
       01  WS-OUT PIC X(10).
       01  WS-IN  PIC X(10).
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT TFILE
           MOVE "FIRSTREC01" TO WS-OUT
           WRITE FILE TFILE FROM WS-OUT
           MOVE "SECONDREC2" TO WS-OUT
           WRITE FILE TFILE FROM WS-OUT
           CLOSE TFILE
           OPEN INPUT TFILE
           READ TFILE INTO WS-IN
               AT END MOVE "Y" TO WS-EOF
           END-READ
           DISPLAY WS-IN
           READ TFILE INTO WS-IN
               AT END MOVE "Y" TO WS-EOF
           END-READ
           DISPLAY WS-IN
           READ TFILE INTO WS-IN
               AT END MOVE "Y" TO WS-EOF
           END-READ
           IF WS-EOF = "Y"
               DISPLAY "END"
           ELSE
               DISPLAY "NOEND"
           END-IF
           CLOSE TFILE
           STOP RUN.
