      *>--- conformance-case
      *> id: pb301-column-reserved-at-every-edition
      *> rules: [SR-8.3.2.1-1, SR-8.3.2.4.1-p1, 2014-SR-8.9-T1,
      *>    2002-SR-8.9-T1, 2014-SR-8.3.1.1-1, 2002-SR-8.3.1.1-1,
      *>    2014-SR-8.3.1.1.3-p1, 2002-SR-8.3.1.1.3-p1]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: pb301-column-reserved-at-every-edition-control
      *> source-format: fixed
      *>---
      *> COLUMN stands in the list of reserved words of every
      *> edition (§1985:IV.8, §2002:8.9, §2014:8.9,
      *> §2023:8.9), so it names no data item. The control
      *> names the item with a word of no list.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB301COLUMNRES.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 COLUMN PIC X(3) VALUE "W22".
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "DONE".
           STOP RUN.
