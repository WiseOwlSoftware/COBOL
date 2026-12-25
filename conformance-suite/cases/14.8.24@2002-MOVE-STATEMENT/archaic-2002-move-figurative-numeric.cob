      *>--- conformance-case
      *> id: archaic-2002-move-figurative-numeric
      *> rules: [2002-GR-14.8.24.3-5, 2014-GR-14.9.24.3-7]
      *> accept: [2002, 2014]
      *> flag: {kind: archaic, at: [2002, 2014]}
      *> control: archaic-2002-move-figurative-numeric-control
      *> source-format: fixed
      *>---
      *> §2002:14.8.24.3 GR5: "MOVE of alphanumeric figurative
      *> constants to numeric items is an archaic feature and its use
      *> should be avoided"; §2014:14.9.24.3 GR7 says it of the
      *> figurative constants other than QUOTE. No control reaches the
      *> statement.
      *> §2002:4.2.11: a warning mechanism is "to indicate use of an
      *> archaic language element". The program is legal, runs, and has
      *> the element at the marked line alone.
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
<<         MOVE HIGH-VALUE TO N.
