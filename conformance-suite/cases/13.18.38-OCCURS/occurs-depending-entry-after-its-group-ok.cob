      *>--- conformance-case
      *> id: occurs-depending-entry-after-its-group-ok
      *> rules: [SR-13.18.38.3-22, 2014-SR-13.18.38.2-22,
      *>    2002-SR-13.16.36.2-20, 1985-SR-VI.5.8.3-10]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of occurs-depending-entry-after-its-group: H
      *> stands before the group G, so no entry follows T.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCDFGO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 2.
       01  R.
           05  H PIC X.
           05  G.
               10  T PIC X OCCURS 1 TO 3 DEPENDING ON N.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
