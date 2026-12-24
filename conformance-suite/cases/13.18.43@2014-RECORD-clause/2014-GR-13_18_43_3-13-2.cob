      *>--- conformance-case
      *> id: 2014-GR-13_18_43_3-13-2
      *> rules: [2014-GR-13.18.43.3-13]
      *> accept: [2014]
      *> requires: [2014-A.3-26, 2014-A.3-29]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.43.3 GR13 (RECORD clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r13 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "f.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS ST.
           SELECT G ASSIGN TO "f.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD F RECORD IS VARYING IN SIZE FROM 1 TO 20 CHARACTERS.
       01 R1 PIC X(3).
       01 R2 PIC X(9).
       FD G RECORD IS VARYING IN SIZE FROM 1 TO 20 CHARACTERS
           DEPENDING ON L.
       01 RG PIC X(20).
       WORKING-STORAGE SECTION.
       01 ST PIC XX.
       01 L PIC 99.
       01 E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
           MOVE "ABC" TO R1
           WRITE R1
           MOVE "DEFGHIJKL" TO R2
           WRITE R2
           CLOSE F
           OPEN I-O F
           READ F AT END CONTINUE END-READ
           MOVE "XYZ" TO R1
           REWRITE R1
           DISPLAY "RW=" ST
           CLOSE F
           OPEN INPUT G
           READ G AT END CONTINUE END-READ
           MOVE L TO E
           DISPLAY "L=" E " [" RG(1:L) "]"
           READ G AT END CONTINUE END-READ
           MOVE L TO E
           DISPLAY "L=" E " [" RG(1:L) "]"
           CLOSE G
           STOP RUN.
