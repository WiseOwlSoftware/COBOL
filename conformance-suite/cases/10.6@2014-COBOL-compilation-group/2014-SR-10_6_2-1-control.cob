      *>--- conformance-case
      *> id: 2014-SR-10_6_2-1-control
      *> rules: [2014-SR-10.6.2-1, 2002-SR-10.5.2-1, SR-10.6.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-10_6_2-1:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. G1621FK IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9.
       PROCEDURE DIVISION RETURNING R.
       END FUNCTION G1621FK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPK.
       PROCEDURE DIVISION.
           DISPLAY "RAN"
           STOP RUN.
       END PROGRAM MAINPK.
