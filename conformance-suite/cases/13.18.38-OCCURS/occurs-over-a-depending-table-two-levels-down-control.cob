      *>--- conformance-case
      *> id: occurs-over-a-depending-table-two-levels-down-control
      *> rules: [SR-13.18.38.3-1, 2014-SR-13.18.38.2-1,
      *>     2002-SR-13.16.36.2-1, 1985-SR-VI.5.8.3-1]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of occurs-over-a-depending-table-two-levels-down:
      *> the same program without the OCCURS clause of G.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCOD2LC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 2.
       01  R.
           05 G. 10 H. 15 E PIC X OCCURS 1 TO 3 DEPENDING N.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
