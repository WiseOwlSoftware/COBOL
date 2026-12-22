      *>--- conformance-case
      *> id: SR-8_10-T1_22-usage
      *> rules: [SR-8.10-T1.22]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.10. A refusal: USAGE FLOAT-DECIMAL-16 with the word
      *> DECIMAL-ENCODING in its USAGE context is read, then refused as
      *> documented non-support (COBOL1564).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ENC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> line 6: recognised phrase, the usage is not supported
       01 D USAGE FLOAT-DECIMAL-16 DECIMAL-ENCODING.
       01 CONTROL-ITEM PIC 9(4) USAGE BINARY.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
