      *>--- conformance-case
      *> id: rewrite_from_edits_the_value
      *> rules: [GR-14.9.35.4-7, SR-14.9.35.3-10]
      *> accept: {from: 2023}
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *>---
      *> Fails if FROM copies the characters of the sender instead of
      *> moving its value.
      *> §2023:14.9.35.4 GR7: REWRITE with FROM is equivalent to "MOVE
      *> identifier-1 TO record-name-1 or MOVE literal-1 TO
      *> record-name-1 according to the rules specified for the MOVE
      *> statement" and the REWRITE without FROM.
      *> The record is numeric-edited: 12.5 from an item without a
      *> decimal point in it is " 12.5", and the literal 7.25 is "
      *> 7.2".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWFROMED.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "rwfromed.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC ZZ9.9.
       WORKING-STORAGE SECTION.
       01 W PIC 99V9 VALUE 12.5.
       PROCEDURE DIVISION.
       M-P.
           OPEN OUTPUT F
           MOVE 888.8 TO R
           WRITE R
           MOVE 999.9 TO R
           WRITE R
           CLOSE F
           OPEN I-O F
           READ F
           REWRITE R FROM W
           READ F
           REWRITE R FROM 7.25
           CLOSE F
           OPEN INPUT F
           READ F
           DISPLAY "[" R "]"
           READ F
           DISPLAY "[" R "]"
           CLOSE F
           STOP RUN.
