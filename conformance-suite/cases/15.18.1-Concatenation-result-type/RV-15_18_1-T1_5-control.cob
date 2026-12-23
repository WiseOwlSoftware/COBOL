      *>--- conformance-case
      *> id: RV-15_18_1-T1_5-control
      *> rules: [RV-15.18.1-T1.5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.18.1. The control. An output test: the program must
      *> translate and run at 2023 and DISPLAY exactly the lines its
      *> .out holds.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N11T15C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NB1 PIC 1(2) USAGE NATIONAL VALUE B"10".
       01 NB2 PIC 1(2) USAGE NATIONAL VALUE B"01".
       01 RN PIC N(4).
       PROCEDURE DIVISION.
           MOVE FUNCTION CONCAT(NB1 NB2) TO RN
           DISPLAY "BOOLN=" RN
           STOP RUN.
