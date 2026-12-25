      *>--- conformance-case
      *> id: content-entry-second-range-ascends
      *> rules: [SR-13.18.63.3-38, 2014-SR-13.18.63.2-31,
      *>    2002-SR-13.16.61.2-28]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> The control of content-entry-second-range-descends: both
      *> ranges ascend.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M52CRDC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 Q PIC 99.
             88 VALUES 1 THRU 3 7 THRU 9 VALID.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
