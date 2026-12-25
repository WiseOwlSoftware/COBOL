      *>--- conformance-case
      *> id: 2002-GR-8_8_4_1_1-p2-control
      *> rules: [2002-GR-8.8.4.1.1-p2, 2014-GR-8.8.4.1.1-p2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> The control of 2002-GR-8_8_4_1_1-p2: the operator is =, and
      *> P1 holds the null address.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELCLS-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P1 USAGE POINTER.
       PROCEDURE DIVISION.
           SET P1 TO NULL.
           IF P1 = NULL
               DISPLAY "POINTER REL"
           END-IF
           STOP RUN.
