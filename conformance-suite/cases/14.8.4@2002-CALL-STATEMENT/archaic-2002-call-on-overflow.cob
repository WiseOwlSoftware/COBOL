      *>--- conformance-case
      *> id: archaic-2002-call-on-overflow
      *> rules: [2002-FMT-14.8.4.1, 2014-FMT-14.9.4.1]
      *> accept: [2002, 2014]
      *> flag: {kind: archaic, at: [2002, 2014]}
      *> control: archaic-2002-call-on-overflow-control
      *> source-format: fixed
      *>---
      *> §2002:14.8.4.1 (§2014:14.9.4.1 is the same format): "ON
      *> OVERFLOW is an archaic feature and its use should be avoided."
      *> The statement is one line, so that is where the phrase stands.
      *> No control reaches it.
      *> §2002:4.2.11: a warning mechanism is "to indicate use of an
      *> archaic language element". The program is legal, runs, and has
      *> the element at the marked line alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBSELEM.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
       NOT-REACHED-P.
<<         CALL "NONE" ON OVERFLOW DISPLAY "O" END-CALL.
