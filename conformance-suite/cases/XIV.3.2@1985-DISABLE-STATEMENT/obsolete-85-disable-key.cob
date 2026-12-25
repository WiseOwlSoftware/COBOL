      *>--- conformance-case
      *> id: obsolete-85-disable-key
      *> rules: [1985-GR-XIV.3.2.1-p1]
      *> accept: [85]
      *> flag: {kind: obsolete, at: [85]}
      *> control: obsolete-85-disable-key-control
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §1985:XIV.3.2.1 p1: "The WITH KEY phrase is an obsolete
      *> element in Standard COBOL". No control reaches the statement,
      *> so no message control system is needed.
      *> §1985:I.1.5.2.3: "A conforming implementation of Standard
      *> COBOL must provide a warning mechanism, which optionally may
      *> be invoked by the user". The program is legal, runs, and has
      *> the element at the marked line alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBSELEM.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CIN FOR INPUT.
       01  CIN-REC PIC X(87).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
       NOT-REACHED-P.
<<         DISABLE INPUT CIN WITH KEY "K".
