      *>--- conformance-case
      *> id: pb1154-goto-in-f3-when-ok
      *> rules: [SR-14.9.17.3-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> The control of pb1154-goto-in-f3-when:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1154E-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       01 M PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM
               ADD 1 TO N
           WHEN EC-I-O
               CONTINUE
           END-PERFORM.
       DONE.
           DISPLAY "END"
           STOP RUN.
