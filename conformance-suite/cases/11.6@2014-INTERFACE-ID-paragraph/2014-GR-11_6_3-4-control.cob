      *>--- conformance-case
      *> id: 2014-GR-11_6_3-4-control
      *> rules: [2002-GR-11.5.3-4, 2014-GR-11.6.3-4, GR-11.6.4-4]
      *> accept: {from: 2002}
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> The control of 2014-GR-11_6_3-4: the same program without the
      *> violation.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. I1634 USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS T.
       PROCEDURE DIVISION.
       METHOD-ID. PUT-IT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X PIC X.
       01 T-A PIC X.
       PROCEDURE DIVISION USING X.
       END METHOD PUT-IT.
       END INTERFACE I1634.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR1634M.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM GR1634M.
