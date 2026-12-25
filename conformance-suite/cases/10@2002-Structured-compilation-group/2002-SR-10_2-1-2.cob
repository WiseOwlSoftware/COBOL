      *>--- conformance-case
      *> id: 2002-SR-10_2-1-2
      *> rules: [2002-SR-10.2-1, 2014-SR-10.3-1]
      *> flag: {kind: syntax, at: [2002, 2014]}
      *> control: 2002-SR-10_2-1-2-control
      *> source-format: fixed
      *>---
      *> §2002:10.2: "A source unit may contain one or more divisions,
      *> specified in the following order": identification, environment,
      *> data, procedure. The environment division header stands before
      *> the identification division of the only source unit. The
      *> control has the two in order.
<<     ENVIRONMENT DIVISION.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ORDEF.
       PROCEDURE DIVISION.
           DISPLAY "ORDER OK"
           STOP RUN.
