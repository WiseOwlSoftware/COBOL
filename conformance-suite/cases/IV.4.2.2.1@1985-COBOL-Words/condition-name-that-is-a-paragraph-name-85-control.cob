      *>--- conformance-case
      *> id: condition-name-that-is-a-paragraph-name-85-control
      *> rules: [1985-SR-IV.4.2.2.1.1-L2.4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of condition-name-that-is-a-paragraph-name-85: the
      *> paragraph has another word.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CNPARAC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  F PIC 9 VALUE 1.
           88  ZQ VALUE 1.
       PROCEDURE DIVISION.
       P0.
           DISPLAY "OK".
           STOP RUN.
       ZP.
           DISPLAY "OK".
