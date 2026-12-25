      *>--- conformance-case
      *> id: obsolete-85-memory-size
      *> rules: [1985-GR-VI.4.4.1-p1]
      *> accept: [85]
      *> flag: {kind: obsolete, at: [85]}
      *> control: obsolete-85-memory-size-control
      *> source-format: fixed
      *>---
      *> §1985:VI.4.4.1 p1: "The MEMORY SIZE clause is an obsolete
      *> element in Standard COBOL".
      *> §1985:I.1.5.2.3: "A conforming implementation of Standard
      *> COBOL must provide a warning mechanism, which optionally may
      *> be invoked by the user". The program is legal, runs, and has
      *> the element at the marked line alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBSELEM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
<<         SUITE-COMPUTER MEMORY SIZE 64000 CHARACTERS.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
