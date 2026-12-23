      *>--- conformance-case
      *> id: SR-8_8_4_2_1-p7-control
      *> rules: [SR-8.8.4.2.1-p7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.8.4.2.1. Control of SR-8_8_4_2_1-p7.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TW3RLC-S8.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-ONE PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       P0.
           DISPLAY "MAIN".
           STOP RUN.
       P1.
           IF WS-ONE = 2 DISPLAY "NO".
