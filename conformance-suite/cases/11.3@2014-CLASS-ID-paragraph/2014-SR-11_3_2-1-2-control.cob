      *>--- conformance-case
      *> id: 2014-SR-11_3_2-1-2-control
      *> rules: [2014-SR-11.3.2-1, 2002-SR-11.2.2-1, SR-11.3.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-11_3_2-1-2:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       CLASS-ID. G1681KK AS "G1681KX".
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. HELLO.
       PROCEDURE DIVISION.
           DISPLAY "HELLO".
       END METHOD HELLO.
       END FACTORY.
       END CLASS G1681KK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPK.
       PROCEDURE DIVISION.
           DISPLAY "RAN"
           STOP RUN.
       END PROGRAM MAINPK.
