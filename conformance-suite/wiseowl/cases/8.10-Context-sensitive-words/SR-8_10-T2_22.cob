      *>--- conformance-case
      *> id: SR-8_10-T2_22
      *> rules: [SR-8.10-T2.22]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.10. One word per program: the context arm that is
      *> documented non-support. A refusal: WiseOwl refuses the program
      *> at 2023 with COBOL1707: the SET statement's screen attribute
      *> format 6; a compiler that accepts it fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S09LOWLIGHT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X VALUE "A".
       SCREEN SECTION.
       01 SG.
          05 SI1 PIC X FROM WS-X.
       PROCEDURE DIVISION.
           SET SG ATTRIBUTE LOWLIGHT ON.
           STOP RUN.
