      *>--- conformance-case
      *> id: 2014-SR-11_6_2-1-2-control
      *> rules: [2014-SR-11.6.2-1, 2002-SR-11.5.2-1, SR-11.6.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-11_6_2-1-2:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. I1621K AS "I1621X".
       END INTERFACE I1621K.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR1621MK.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM SR1621MK.
