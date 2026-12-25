      *>--- conformance-case
      *> id: l1c18-method-prototype-final-control
      *> rules: [SR-11.7.3-8, GR-11.7.1-p1, 2014-SR-11.7.2-8,
      *>    2002-SR-11.6.2-8, 2002-GR-11.6-p1, 2014-GR-11.7-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of l1c18-method-prototype-final:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C18GK.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
       END PROGRAM L1C18GK.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. L1C18GIK.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       END METHOD PING.
       END INTERFACE L1C18GIK.
