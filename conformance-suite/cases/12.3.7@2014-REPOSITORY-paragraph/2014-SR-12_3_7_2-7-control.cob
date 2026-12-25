      *>--- conformance-case
      *> id: 2014-SR-12_3_7_2-7-control
      *> rules: [2014-SR-12.3.7.2-7, 2002-SR-12.2.7.2-7, SR-12.3.8.3-7, 2002-SR-12.2.7.2-9, 2014-SR-12.3.7.2-9, SR-12.3.8.3-9]
      *> accept: {from: 2002}
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-12_3_7_2-7:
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
       PROGRAM-ID. S021R3K.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE PIFK
           INTERFACE ITEMIK
           CLASS ITEMCK INTERFACE J EXPANDS PIFK USING ITEMCK.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM S021R3K.
