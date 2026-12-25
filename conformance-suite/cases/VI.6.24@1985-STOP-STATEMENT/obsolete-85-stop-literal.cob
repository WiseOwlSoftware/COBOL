      *>--- conformance-case
      *> id: obsolete-85-stop-literal
      *> rules: [1985-GR-VI.6.24.1-p1]
      *> accept: [85]
      *> flag: {kind: obsolete, at: [85]}
      *> control: obsolete-85-stop-literal-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.24.1 p1: "The literal variation of the STOP
      *> statement is an obsolete element in Standard COBOL". No
      *> control reaches the statement, so no operator is needed.
      *> §1985:I.1.5.2.3: "A conforming implementation of Standard
      *> COBOL must provide a warning mechanism, which optionally may
      *> be invoked by the user". The program is legal, runs, and has
      *> the element at the marked line alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBSELEM.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
       NOT-REACHED-P.
<<         STOP "WAIT".
