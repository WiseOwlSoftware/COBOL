      *>--- conformance-case
      *> id: obsolete-85-all-literal-numeric
      *> rules: [1985-SR-IV.4.2.2.2.3-L3.2]
      *> accept: [85]
      *> flag: {kind: obsolete, at: [85]}
      *> control: obsolete-85-all-literal-numeric-control
      *> source-format: fixed
      *>---
      *> §1985:IV.4.2.2.2.3: ALL literal, its literal longer than one
      *> character, associated with a numeric data item is an obsolete
      *> feature. The string has the size of N (rule 2.1 of the same
      *> list): 1212.
      *> §1985:I.1.5.2.3: "A conforming implementation of Standard
      *> COBOL must provide a warning mechanism, which optionally may
      *> be invoked by the user". The program is legal, runs, and has
      *> the element at the marked line alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBSELEM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
           05  N PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
<<         MOVE ALL "12" TO N.
           DISPLAY R.
           STOP RUN.
