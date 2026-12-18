      *>--- conformance-case
      *> id: 2002-SR-13_3_4_2-2
      *> rules: [2002-SR-13.3.4.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.3.4.2 SR2 (File description entry). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FDORDER.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT TFILE ASSIGN TO "FDORDTST.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  TFILE
           RECORD CONTAINS 10 CHARACTERS
           BLOCK CONTAINS 1 RECORDS.
       01  TREC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT TFILE
           MOVE "ABCDEFGHIJ" TO TREC
           WRITE TREC
           MOVE "KLMNOPQRST" TO TREC
           WRITE TREC
           CLOSE TFILE
           OPEN INPUT TFILE
           PERFORM UNTIL WS-EOF = "Y"
               READ TFILE
                   AT END
                       MOVE "Y" TO WS-EOF
                   NOT AT END
                       DISPLAY TREC
               END-READ
           END-PERFORM
           CLOSE TFILE
           DISPLAY "EOF"
           STOP RUN.
