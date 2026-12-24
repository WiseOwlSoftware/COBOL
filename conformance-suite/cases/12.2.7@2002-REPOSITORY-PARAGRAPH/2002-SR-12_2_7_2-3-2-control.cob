      *>--- conformance-case
      *> id: 2002-SR-12_2_7_2-3-2-control
      *> rules: [2002-SR-12.2.7.2-3, 2014-SR-12.3.7.2-3, SR-12.3.8.3-3]
      *> accept: {from: 2002}
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> The control of 2002-SR-12_2_7_2-3-2:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       CLASS-ID. ITEMK.
       END CLASS ITEMK.
       IDENTIFICATION DIVISION.
       CLASS-ID. PBOXK USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS T.
       END CLASS PBOXK.
       IDENTIFICATION DIVISION.
       CLASS-ID. POUTERK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PBOXK
           CLASS ITEMK
           CLASS IBOX EXPANDS PBOXK USING ITEMK.
       END CLASS POUTERK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPK.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM MAINPK.
