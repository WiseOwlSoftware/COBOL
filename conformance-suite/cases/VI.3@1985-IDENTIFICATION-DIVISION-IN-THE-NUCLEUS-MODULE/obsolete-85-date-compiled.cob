      *>--- conformance-case
      *> id: obsolete-85-date-compiled
      *> rules: [1985-GR-VI.3.2-p2, 1985-SR-IV.4.2.2.4-p1]
      *> accept: [85]
      *> flag: {kind: obsolete, at: [85]}
      *> control: obsolete-85-date-compiled-control
      *> source-format: fixed
      *>---
      *> §1985:VI.3.2 p2: the DATE-COMPILED paragraph is one of the
      *> "obsolete elements in Standard COBOL", and its comment-entry
      *> is one (§1985:IV.4.2.2.4 p1).
      *> §1985:I.1.5.2.3: "A conforming implementation of Standard
      *> COBOL must provide a warning mechanism, which optionally may
      *> be invoked by the user". The program is legal, runs, and has
      *> the element at the marked line alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBSELEM.
<<     DATE-COMPILED. ANOTHER DAY.
       ENVIRONMENT DIVISION.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
