      *>--- conformance-case
      *> id: pb988-end-method-interface-mismatch-control
      *> rules: [SR-10.7.3-5, 2014-SR-10.7.2-5, 2002-SR-10.6.2-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of pb988-end-method-interface-mismatch:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. PB988IK.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       END METHOD PING.
       END INTERFACE PB988IK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB988IMK.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM PB988IMK.
