      *>--- conformance-case
      *> id: archaic-2002-next-sentence-search-control
      *> rules: [2002-FMT-14.8.34.1, 2014-FMT-14.9.34.1, FMT-14.9.37.2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of archaic-2002-next-sentence-search: the program
      *> without the archaic element, which has the place marked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBSELEM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05  E PIC 9 OCCURS 3 INDEXED BY I.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "123" TO T.
           SET I TO 1.
           SEARCH E
<<             WHEN E (I) = 2 CONTINUE.
           DISPLAY "OK".
           STOP RUN.
