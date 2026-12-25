      *>--- conformance-case
      *> id: two-interface-definitions-of-one-interface-name
      *> rules: [2002-SR-8.4.5.3-p4, 2014-SR-8.4.5.3-p4, SR-8.4.6.4-p4]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: two-interface-definitions-of-one-interface-name-control
      *>---
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IFUNIQ AS "IFUNIQ-ONE".
       END INTERFACE IFUNIQ.
       IDENTIFICATION DIVISION.
<<     INTERFACE-ID. IFUNIQ AS "IFUNIQ-TWO".
       END INTERFACE IFUNIQ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IFUSER.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM IFUSER.
