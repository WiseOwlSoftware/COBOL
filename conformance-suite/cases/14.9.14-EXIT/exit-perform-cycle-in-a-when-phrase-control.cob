      *>--- conformance-case
      *> id: exit-perform-cycle-in-a-when-phrase-control
      *> rules: [SR-14.9.14.3-8]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> The control of exit-perform-cycle-in-a-when-phrase: EXIT
      *> PERFORM without CYCLE, which §2023:14.9.14.3 SR8 permits in an
      *> exception-checking PERFORM statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXPCYWC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM
               ADD 1 TO N
           WHEN EC-I-O
               EXIT PERFORM
           END-PERFORM.
           IF N = 1 DISPLAY "ONE".
           STOP RUN.
