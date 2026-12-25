      *>--- conformance-case
      *> id: pb3957-order-reserved-at-every-edition-control
      *> rules: [SR-8.3.2.1-1, 2014-SR-8.9-T2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of pb3957-order-reserved-at-every-edition:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3957ORDR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ORDER-A PIC X VALUE "7".
       PROCEDURE DIVISION.
       P-MAIN.
           DISPLAY "DONE".
           STOP RUN.
