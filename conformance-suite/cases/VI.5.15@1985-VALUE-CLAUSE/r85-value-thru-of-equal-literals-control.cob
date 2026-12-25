      *>--- conformance-case
      *> id: r85-value-thru-of-equal-literals-control
      *> rules: [1985-GR-VI.5.15.5-2, 2002-SR-13.16.61.2-18,
      *>    2014-SR-13.18.63.2-21, SR-13.18.63.3-26]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of r85-value-thru-of-equal-literals: literal-2 is
      *> less than literal-3 by one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85VTEQC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 6.
           88  C VALUE 5 THRU 6.
       PROCEDURE DIVISION.
       P1.
           IF C DISPLAY "IN RANGE" ELSE DISPLAY "OUT OF RANGE".
           STOP RUN.
