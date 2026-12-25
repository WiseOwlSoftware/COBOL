      *>--- conformance-case
      *> id: 2014-SR-13_18_38_2-28-control
      *> rules: [2014-SR-13.18.38.2-28, SR-13.18.38.3-28]
      *> accept: {from: 2014}
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-13_18_38_2-28: the same program without
      *> the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCDYEQC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
           05 T PIC X OCCURS DYNAMIC CAPACITY IN C FROM 3 TO 4.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
