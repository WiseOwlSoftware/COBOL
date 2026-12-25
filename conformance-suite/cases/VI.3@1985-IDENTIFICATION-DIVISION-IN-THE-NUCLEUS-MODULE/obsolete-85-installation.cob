      *>--- conformance-case
      *> id: obsolete-85-installation
      *> rules: [1985-GR-VI.3.2-p2, 1985-SR-IV.4.2.2.4-p1]
      *> accept: [85]
      *> flag: {kind: obsolete, at: [85]}
      *> control: obsolete-85-installation-control
      *> source-format: fixed
      *>---
      *> §1985:VI.3.2 p2: the INSTALLATION paragraph is one of the
      *> "obsolete elements in Standard COBOL", and its comment-entry
      *> is one (§1985:IV.4.2.2.4 p1).
      *> §1985:I.1.5.2.3: "A conforming implementation of Standard
      *> COBOL must provide a warning mechanism, which optionally may
      *> be invoked by the user". The program is legal, runs, and has
      *> the element at the marked line alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBSELEM.
<<     INSTALLATION. A COMPUTER CENTER.
       ENVIRONMENT DIVISION.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
