      *>--- conformance-case
      *> id: pb1154-file-sort-in-f3-control
      *> rules: [SR-14.9.40.3-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> Control of pb1154-file-sort-in-f3: the SORT statement stands
      *> outside the exception-checking PERFORM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1154J.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb1154j1.dat"
               ORGANIZATION LINE SEQUENTIAL.
           SELECT F2 ASSIGN TO "pb1154j2.dat"
               ORGANIZATION LINE SEQUENTIAL.
           SELECT SF ASSIGN TO "pb1154js.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(4).
       FD F2.
       01 R2 PIC X(4).
       SD SF.
       01 SR.
          05 SK PIC 9(4).
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1
           MOVE "1234" TO R1
           WRITE R1
           CLOSE F1
           SORT SF ASCENDING KEY SK USING F1 GIVING F2.
           PERFORM
               CONTINUE
           WHEN EC-I-O
               DISPLAY "A"
           END-PERFORM.
           DISPLAY "DONE"
           STOP RUN.
