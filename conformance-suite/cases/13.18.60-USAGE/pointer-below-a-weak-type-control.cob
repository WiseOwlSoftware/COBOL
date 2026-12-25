      *>--- conformance-case
      *> id: pointer-below-a-weak-type-control
      *> rules: [2002-SR-13.16.58.2-13, 2014-SR-13.18.60.2-14,
      *>    SR-13.18.60.3-14]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of pointer-below-a-weak-type: the same program
      *> without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PTRWEAKC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T TYPEDEF STRONG. 05 P USAGE POINTER. 05 N PIC 9.
       01  V TYPE T.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
