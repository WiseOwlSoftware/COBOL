      *>--- conformance-case
      *> id: archaic-2002-next-sentence-if
      *> rules: [2002-FMT-14.8.18.1, 2014-FMT-14.9.18.1, FMT-14.9.19.2]
      *> accept: {from: 2002}
      *> flag: {kind: archaic, at: {from: 2002}}
      *> control: archaic-2002-next-sentence-if-control
      *> source-format: fixed
      *>---
      *> §2002:14.8.18.1 (§2014:14.9.18.1 and §2023:14.9.19.2 are the
      *> same format): "NEXT SENTENCE is an archaic feature".
      *> §2002:4.2.11: a warning mechanism is "to indicate use of an
      *> archaic language element". The program is legal, runs, and has
      *> the element at the marked line alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBSELEM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
<<         IF N = 1 NEXT SENTENCE ELSE DISPLAY "NO".
           DISPLAY "OK".
           STOP RUN.
