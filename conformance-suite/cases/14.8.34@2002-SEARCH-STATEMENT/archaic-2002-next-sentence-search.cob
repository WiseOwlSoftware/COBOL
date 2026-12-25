      *>--- conformance-case
      *> id: archaic-2002-next-sentence-search
      *> rules: [2002-FMT-14.8.34.1, 2014-FMT-14.9.34.1, FMT-14.9.37.2]
      *> accept: {from: 2002}
      *> flag: {kind: archaic, at: {from: 2002}}
      *> control: archaic-2002-next-sentence-search-control
      *> source-format: fixed
      *>---
      *> §2002:14.8.34.1 (§2014:14.9.34.1 and §2023:14.9.37.2 are the
      *> same format): "NEXT SENTENCE is an archaic feature".
      *> §2002:4.2.11: a warning mechanism is "to indicate use of an
      *> archaic language element". The program is legal, runs, and has
      *> the element at the marked line alone.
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
<<             WHEN E (I) = 2 NEXT SENTENCE.
           DISPLAY "OK".
           STOP RUN.
