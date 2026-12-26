      *>--- conformance-case
      *> id: occurs-depending-entry-after-its-subordinates-ok
      *> rules: [SR-13.18.38.3-22, 2014-SR-13.18.38.2-22,
      *>    2002-SR-13.16.36.2-20, 1985-SR-VI.5.8.3-10]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of occurs-depending-entry-after-its-subordinates:
      *> Z stands before T, so only the entries subordinate to T
      *> follow it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCDFSC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 2.
       01  R.
           05  Z PIC X.
           05  T OCCURS 1 TO 3 DEPENDING ON N.
               10  A PIC X.
               10  B PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
