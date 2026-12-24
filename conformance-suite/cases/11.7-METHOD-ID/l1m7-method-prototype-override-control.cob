      *>--- conformance-case
      *> id: l1m7-method-prototype-override-control
      *> rules: [SR-11.7.3-2, 2014-SR-11.7.2-2, 2002-SR-11.6.2-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of l1m7-method-prototype-override:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1M7OVMK.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
       END PROGRAM L1M7OVMK.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. L1M7OVIK.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       END METHOD PING.
       END INTERFACE L1M7OVIK.
