      *>--- conformance-case
      *> id: obsolete-85-alter
      *> rules: [1985-GR-VI.6.7.1-p1]
      *> accept: [85]
      *> flag: {kind: obsolete, at: [85]}
      *> control: obsolete-85-alter-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.7.1 p1: "The ALTER statement is an obsolete element
      *> in Standard COBOL". It is executed, so the GO TO of SWITCH-P
      *> goes to NEW-P.
      *> §1985:I.1.5.2.3: "A conforming implementation of Standard
      *> COBOL must provide a warning mechanism, which optionally may
      *> be invoked by the user". The program is legal, runs, and has
      *> the element at the marked line alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBSELEM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
<<         ALTER SWITCH-P TO PROCEED TO NEW-P.
       SWITCH-P.
           GO TO OLD-P.
       OLD-P.
           DISPLAY "OLD".
           STOP RUN.
       NEW-P.
           DISPLAY "NEW".
           STOP RUN.
