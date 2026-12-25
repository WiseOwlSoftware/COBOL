      *>--- conformance-case
      *> id: 2014-SR-13_18_5_2-2-ok
      *> rules: [SR-13.18.5.3-2, 2014-SR-13.18.5.2-2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-13_18_5_2-2: the same program without the
      *> violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C2B0139977.
      * SR2: a dynamic-length elementary item.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X BASED.
       PROCEDURE DIVISION.
           STOP RUN.
