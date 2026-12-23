      *>--- conformance-case
      *> id: SR-8_8_4_2_1-p7
      *> rules: [SR-8.8.4.2.1-p7]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: SR-8_8_4_2_1-p7-control
      *> source-format: fixed
      *>---
      *> §2023:8.8.4.2.1. A relation condition references at least one data item or
      *> function.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TW3RLT-S8.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-ONE PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       P0.
           DISPLAY "MAIN".
           STOP RUN.
       P1.
<<         IF 1 = 2 DISPLAY "NO".
