      *>--- conformance-case
      *> id: sort-second-file-sort-merge-file-control
      *> rules: [2002-SR-14.8.36.2-8, 2014-SR-14.9.36.2-8,
      *>    SR-14.9.40.3-8, 1985-SR-XI.4.4.3-6]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of sort-using-second-file-sort-merge-file and of
      *> sort-giving-second-file-sort-merge-file: all four files are
      *> described in file description entries (§1985:XI.4.4.3 SR6). The
      *> second GIVING file has the records of both USING files in
      *> order.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M609SC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S2 ASSIGN TO "M609SC.TM2".
           SELECT SW ASSIGN TO "M609SC.TMP".
           SELECT F1 ASSIGN TO "M609SC.IN1".
           SELECT F3 ASSIGN TO "M609SC.IN3".
           SELECT F2 ASSIGN TO "M609SC.OU2".
           SELECT F4 ASSIGN TO "M609SC.OU4".
       DATA DIVISION.
       FILE SECTION.
       SD  SW.
       01  SR.
           05 SK PIC 9(4).
       SD  S2.
       01  S2-REC PIC 9(4).
       FD  F1.
       01  R1 PIC 9(4).
       FD  F3.
       01  R3 PIC 9(4).
       FD  F2.
       01  R2 PIC 9(4).
       FD  F4.
       01  R4 PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1 F3.
           MOVE 1234 TO R1.
           WRITE R1.
           MOVE 1111 TO R3.
           WRITE R3.
           CLOSE F1 F3.
           SORT SW ASCENDING KEY SK USING F1 F3 GIVING F2 F4.
           OPEN INPUT F4.
           READ F4 AT END DISPLAY "NO RECORD".
           DISPLAY R4.
           READ F4 AT END DISPLAY "NO RECORD".
           DISPLAY R4.
           CLOSE F4.
           STOP RUN.
