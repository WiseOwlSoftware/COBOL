      *>--- conformance-case
      *> id: obsolete-2014-move-quote-numeric
      *> rules: [2014-GR-14.9.24.3-7]
      *> accept: [2014]
      *> flag: {kind: obsolete, at: [2014]}
      *> control: obsolete-2014-move-quote-numeric-control
      *> source-format: fixed
      *>---
      *> §2014:14.9.24.3 GR7: "MOVE of the figurative constant QUOTE or
      *> QUOTES to a numeric data item is an obsolete feature". No
      *> control reaches the statement.
      *> §2014:4.2.13: a warning mechanism is "to indicate use of an
      *> obsolete element". The program is legal, runs, and has the
      *> element at the marked line alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBSELEM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
       NOT-REACHED-P.
<<         MOVE QUOTE TO N.
