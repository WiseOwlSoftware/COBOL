      *>--- conformance-case
      *> id: 2002-SR-10_2-3-2
      *> rules: [2002-SR-10.2-3, 2014-SR-10.3-3, 2002-SR-10.2-4,
      *>    2014-SR-10.3-4]
      *> flag: {kind: syntax, at: [2002, 2014]}
      *> control: 2002-SR-10_2-3-2-control
      *> source-format: fixed
      *>---
      *> §2002:10.2: "A source unit may contain one or more divisions,
      *> specified in the following order": identification, environment,
      *> data, procedure. The data division stands after the procedure
      *> division. The control has the two in order.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ORDPD.
       PROCEDURE DIVISION.
           DISPLAY "ORDER OK"
           STOP RUN.
<<     DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9.
       END PROGRAM ORDPD.
