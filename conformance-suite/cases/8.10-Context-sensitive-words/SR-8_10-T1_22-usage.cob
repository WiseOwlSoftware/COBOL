      *>--- conformance-case
      *> id: SR-8_10-T1_22-usage
      *> rules: [SR-8.10-T1.22]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.10. The word DECIMAL-ENCODING in its USAGE context. An
      *> output test: the program must translate and run at 2023 and
      *> DISPLAY exactly the lines its .out holds.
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
