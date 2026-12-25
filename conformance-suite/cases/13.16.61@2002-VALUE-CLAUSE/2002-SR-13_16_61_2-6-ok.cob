      *>--- conformance-case
      *> id: 2002-SR-13_16_61_2-6-ok
      *> rules: [SR-13.18.63.3-10, 2002-SR-13.16.61.2-6,
      *>    2014-SR-13.18.63.2-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2002-SR-13_16_61_2-6: the same program without the
      *> violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C2DBBAB326.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B-ITEM PIC 1(4) VALUE B"1010".
       PROCEDURE DIVISION.
           DISPLAY "DONE".
           STOP RUN.
