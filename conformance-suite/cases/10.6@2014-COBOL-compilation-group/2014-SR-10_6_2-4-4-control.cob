      *>--- conformance-case
      *> id: 2014-SR-10_6_2-4-4-control
      *> rules: [2014-SR-10.6.2-4, 2002-SR-10.5.2-5, SR-10.6.2-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-10_6_2-4-4:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G1624PK IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 9(4).
       PROCEDURE DIVISION USING L.
       END PROGRAM G1624PK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPK.
       PROCEDURE DIVISION.
           DISPLAY "RAN"
           STOP RUN.
       END PROGRAM MAINPK.
