      *>--- conformance-case
      *> id: SR-8_10-T1_24
      *> rules: [SR-8.10-T1.24]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.10. One word per program: the context arm that is
      *> documented non-support. A refusal: WiseOwl refuses the program
      *> at 2023 with COBOL1560: the ERASE clause; a compiler that
      *> accepts it fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S09EOS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X VALUE "A".
       SCREEN SECTION.
       01 SG.
          05 SI1 ERASE EOS.
       PROCEDURE DIVISION.
           STOP RUN.
