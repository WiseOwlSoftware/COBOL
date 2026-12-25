      *>--- conformance-case
      *> id: obsolete-85-segment-limit
      *> rules: [1985-GR-XVI.1.1-p2]
      *> accept: [85]
      *> flag: {kind: obsolete, at: [85]}
      *> control: obsolete-85-segment-limit-control
      *> requires: [segment-limit-removed-2002]
      *> source-format: fixed
      *>---
      *> §1985:XVI.1.1 p2: "The Segmentation module is an obsolete
      *> element in Standard COBOL". The SEGMENT-LIMIT clause is its
      *> language element.
      *> §1985:I.1.5.2.3: "A conforming implementation of Standard
      *> COBOL must provide a warning mechanism, which optionally may
      *> be invoked by the user". The program is legal, runs, and has
      *> the element at the marked line alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBSELEM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
<<         SUITE-COMPUTER SEGMENT-LIMIT IS 20.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
