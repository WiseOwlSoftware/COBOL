      *>--- conformance-case
      *> id: archaic-2002-next-sentence-if-control
      *> rules: [2002-FMT-14.8.18.1, 2014-FMT-14.9.18.1, FMT-14.9.19.2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of archaic-2002-next-sentence-if: the program
      *> without the archaic element, which has the place marked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBSELEM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
<<         IF N = 1 CONTINUE ELSE DISPLAY "NO".
           DISPLAY "OK".
           STOP RUN.
