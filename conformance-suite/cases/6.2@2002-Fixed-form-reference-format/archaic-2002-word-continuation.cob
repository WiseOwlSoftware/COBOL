      *>--- conformance-case
      *> id: archaic-2002-word-continuation
      *> rules: [2002-SR-6.2.4-p2, 2014-SR-6.3.4-p2, 2002-GR-6.2.4-p9]
      *> accept: [2002, 2014]
      *> flag: {kind: archaic, at: [2002, 2014]}
      *> control: archaic-2002-word-continuation-control
      *> source-format: fixed
      *>---
      *> §2002:6.2.4 p2 (§2014:6.3.4 p2 is the same rule):
      *> "Continuation of COBOL words is an archaic feature and its use
      *> should be avoided". The word is WS-COUNTER; it "is identified
      *> by a fixed continuation indicator in the continuation line",
      *> which is marked.
      *> §2002:4.2.11: a warning mechanism is "to indicate use of an
      *> archaic language element". The program is legal, runs, and has
      *> the element at the marked line alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBSELEM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-COUNTER PIC X VALUE "7".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY                                             WS-COU
<<    -    NTER.
           STOP RUN.
