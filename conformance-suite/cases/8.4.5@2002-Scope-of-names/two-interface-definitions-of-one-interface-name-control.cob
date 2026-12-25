      *>--- conformance-case
      *> id: two-interface-definitions-of-one-interface-name-control
      *> rules: [2002-SR-8.4.5.3-p4, 2014-SR-8.4.5.3-p4, SR-8.4.6.4-p4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> two-interface-definitions-of-one-interface-name:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IFUNIQ AS "IFUNIQ-ONE".
       END INTERFACE IFUNIQ.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IFOTHR AS "IFUNIQ-TWO".
       END INTERFACE IFOTHR.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IFUSER.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM IFUSER.
