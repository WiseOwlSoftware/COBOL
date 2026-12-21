      *>--- conformance-case
      *> id: 2002-GR-13_16_41_3-19-2
      *> rules: [2002-GR-13.16.41.3-19]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.41.3 GR19 (RECORD clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. F3BOUND.
      * §2002:13.16.41.3 GR19 a): a WRITE of a record of fewer than
      * integer-4 or more than integer-5 bytes is unsuccessful; the
      * I-O status is 44 (§2002:9.1.12.6 item 4 c, format 3 producing
      * variable-length records, DOC-A.1-148). Only the in-range record
      * reaches the file.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F3 ASSIGN TO "F3BOUND.DAT"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS S3.
       DATA DIVISION.
       FILE SECTION.
       FD  F3 RECORD CONTAINS 4 TO 9 CHARACTERS.
       01  R3.
           05  R3-H PIC X.
           05  R3-T PIC X OCCURS 0 TO 9 DEPENDING ON N3.
       WORKING-STORAGE SECTION.
       01  N3  PIC 99.
       01  S3  PIC XX.
       01  WX  PIC X(12).
       01  EOF PIC 9 VALUE 0.
       PROCEDURE DIVISION.
           OPEN OUTPUT F3
           MOVE 9 TO N3
           MOVE "S" TO R3-H
           MOVE "Z" TO R3-T(1)
           MOVE 1 TO N3
           WRITE R3
           DISPLAY "W2 " S3
           MOVE 9 TO N3
           MOVE "L123456789" TO R3
           WRITE R3
           DISPLAY "W10 " S3
           MOVE 5 TO N3
           MOVE "G12345" TO R3
           WRITE R3
           DISPLAY "W6 " S3
           CLOSE F3
           OPEN INPUT F3
           PERFORM UNTIL EOF = 1
             MOVE SPACES TO WX
             READ F3 INTO WX AT END MOVE 1 TO EOF
               NOT AT END DISPLAY "R [" WX "]"
             END-READ
           END-PERFORM
           CLOSE F3
           DISPLAY "END"
           STOP RUN.
