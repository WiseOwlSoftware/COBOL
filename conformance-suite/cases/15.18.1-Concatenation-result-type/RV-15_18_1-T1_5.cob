      *>--- conformance-case
      *> id: RV-15_18_1-T1_5
      *> rules: [RV-15.18.1-T1.5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.18.1. Table 16 refuses the move the function type
      *> gives. A refusal: WiseOwl refuses the program at 2023 with
      *> COBOL0819; a compiler that accepts it fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N11T15.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NB1 PIC 1(2) USAGE NATIONAL VALUE B"10".
       01 NB2 PIC 1(2) USAGE NATIONAL VALUE B"01".
       01 RX PIC X(4).
       PROCEDURE DIVISION.
           MOVE FUNCTION CONCAT(NB1 NB2) TO RX. *> <<
           STOP RUN.
