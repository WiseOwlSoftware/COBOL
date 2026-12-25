      *>--- conformance-case
      *> id: pb1154-exit-perform-cycle-in-f3-ok
      *> rules: [SR-14.9.14.3-8]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> The control of pb1154-exit-perform-cycle-in-f3:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1154C-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       01 M PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM
               ADD 1 TO N
               EXIT PERFORM
           WHEN EC-I-O
               DISPLAY "A"
           END-PERFORM.
           IF N = 1 DISPLAY "ONE".
           STOP RUN.
