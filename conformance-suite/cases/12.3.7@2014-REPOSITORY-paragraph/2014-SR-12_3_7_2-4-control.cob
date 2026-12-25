      *>--- conformance-case
      *> id: 2014-SR-12_3_7_2-4-control
      *> rules: [2014-SR-12.3.7.2-4, 2002-SR-12.2.7.2-4, SR-12.3.8.3-4, SR-12.3.8.3-6]
      *> accept: {from: 2002}
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-12_3_7_2-4:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       CLASS-ID. ITEMCK.
       END CLASS ITEMCK.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. ITEMIK.
       END INTERFACE ITEMIK.
       IDENTIFICATION DIVISION.
       CLASS-ID. PBOXK USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS T.
       END CLASS PBOXK.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. PIFK USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS T.
       END INTERFACE PIFK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S021RK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PBOXK
           INTERFACE ITEMIK
           CLASS ITEMCK CLASS B EXPANDS PBOXK USING ITEMCK.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM S021RK.
