      *>--- conformance-case
      *> id: 2014-SR-10_6_2-4-6-control
      *> rules: [2014-SR-10.6.2-4, 2002-SR-10.5.2-5, SR-10.6.2-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-10_6_2-4-6:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. G1PK IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 9(4).
       01 R PIC 9.
       PROCEDURE DIVISION USING L RETURNING R.
       END FUNCTION G1PK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPK.
       PROCEDURE DIVISION.
           DISPLAY "RAN"
           STOP RUN.
       END PROGRAM MAINPK.
