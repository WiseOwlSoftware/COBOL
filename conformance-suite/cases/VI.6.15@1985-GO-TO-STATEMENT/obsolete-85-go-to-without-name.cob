      *>--- conformance-case
      *> id: obsolete-85-go-to-without-name
      *> rules: [1985-GR-VI.6.15.1-p1]
      *> accept: [85]
      *> flag: {kind: obsolete, at: [85]}
      *> control: obsolete-85-go-to-without-name-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.15.1 p1: "The optionality of procedure-name-1 in
      *> format 1 of the GO TO statement is an obsolete element in
      *> Standard COBOL". No control reaches the statement, so none has
      *> to alter it first (§1985:VI.6.15.4 GR2).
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
<<         GO TO.
