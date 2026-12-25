      *>--- conformance-case
      *> id: 2002-SR-11_2_2-9-2-control
      *> rules: [2002-SR-11.2.2-9, 2014-SR-11.3.2-8, SR-11.3.3-8]
      *> accept: {from: 2002}
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> The control of 2002-SR-11_2_2-9-2:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       CLASS-ID. BoxK USING Elem.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Elem.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       END FACTORY.
       END CLASS BoxK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPRGK.
       PROCEDURE DIVISION.
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM MAINPRGK.
