      *>--- conformance-case
      *> id: FMT-12_4_5_14_2
      *> rules: [FMT-12.4.5.14.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:12.4.5.14.2 (RESERVE clause). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RESTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "RESF1.DAT"
               RESERVE 2 AREAS
               ORGANIZATION IS SEQUENTIAL.
           SELECT F2 ASSIGN TO "RESF2.DAT"
               RESERVE 1.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(5).
       FD F2.
       01 R2 PIC X(5).
       WORKING-STORAGE SECTION.
       01 WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1 F2
           MOVE "ALPHA" TO R1
           WRITE R1
           MOVE "BRAVO" TO R1
           WRITE R1
           MOVE "DELTA" TO R2
           WRITE R2
           CLOSE F1 F2
           OPEN INPUT F1 F2
           READ F1
               AT END MOVE "Y" TO WS-EOF
               NOT AT END DISPLAY R1
           END-READ
           READ F1
               AT END MOVE "Y" TO WS-EOF
               NOT AT END DISPLAY R1
           END-READ
           READ F1
               AT END DISPLAY "F1 EOF"
               NOT AT END DISPLAY R1
           END-READ
           READ F2
               AT END DISPLAY "F2 EOF"
               NOT AT END DISPLAY R2
           END-READ
           CLOSE F1 F2
           STOP RUN.
