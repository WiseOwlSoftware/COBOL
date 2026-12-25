      *>--- conformance-case
      *> id: obsolete-2014-arithmetic-standard
      *> rules: [2014-GR-11.9.4.2-2]
      *> accept: [2014]
      *> flag: {kind: obsolete, at: [2014]}
      *> control: obsolete-2014-arithmetic-standard-control
      *> requires: [arithmetic-standard-2002]
      *> source-format: fixed
      *>---
      *> §2014:11.9.4.2 GR2: "Standard arithmetic is an obsolete
      *> feature of standard COBOL."
      *> §2014:4.2.13: a warning mechanism is "to indicate use of an
      *> obsolete element". The program is legal, runs, and has the
      *> element at the marked line alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBSELEM.
       OPTIONS.
<<         ARITHMETIC IS STANDARD.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
