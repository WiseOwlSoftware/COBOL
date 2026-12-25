      *>--- conformance-case
      *> id: 2014-SR-10_7_2-6-control
      *> rules: [2014-SR-10.7.2-6, 2002-SR-10.6.2-6, SR-10.7.3-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-10_7_2-6:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. G1672IK.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       END METHOD PING.
       END INTERFACE G1672IK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPK.
       PROCEDURE DIVISION.
           DISPLAY "RAN"
           STOP RUN.
       END PROGRAM MAINPK.
