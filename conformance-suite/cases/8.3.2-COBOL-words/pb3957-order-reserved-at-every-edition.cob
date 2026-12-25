      *>--- conformance-case
      *> id: pb3957-order-reserved-at-every-edition
      *> rules: [SR-8.3.2.1-1, 2014-SR-8.9-T2, 2014-SR-8.3.1.1-1]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: pb3957-order-reserved-at-every-edition-control
      *> source-format: fixed
      *>---
      *> ORDER stands in the list of reserved words of every
      *> edition (§1985:IV.8, §2002:8.9, §2014:8.9,
      *> §2023:8.9), so it names no data item. The control
      *> names the item with a word of no list.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3957ORDR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 ORDER PIC X VALUE "7".
       PROCEDURE DIVISION.
       P-MAIN.
           DISPLAY "DONE".
           STOP RUN.
