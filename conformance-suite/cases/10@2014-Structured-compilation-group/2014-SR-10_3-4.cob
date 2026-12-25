      *>--- conformance-case
      *> id: 2014-SR-10_3-4
      *> rules: [2002-SR-10.2-2, 2014-SR-10.3-2, 2002-SR-10.2-4,
      *>    2014-SR-10.3-4]
      *> flag: {kind: syntax, at: [2002, 2014]}
      *> control: 2014-SR-10_3-4-control
      *> source-format: fixed
      *>---
      *> §2002:10.2: "A source unit may contain one or more divisions,
      *> specified in the following order": identification, environment,
      *> data, procedure. The environment division stands after the
      *> procedure division. The control has the two in order.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ORDEP.
       PROCEDURE DIVISION.
           DISPLAY "ORDER OK"
           STOP RUN.
<<     ENVIRONMENT DIVISION.
       END PROGRAM ORDEP.
