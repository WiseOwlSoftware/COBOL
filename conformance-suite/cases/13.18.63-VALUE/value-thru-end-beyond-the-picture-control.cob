      *>--- conformance-case
      *> id: value-thru-end-beyond-the-picture-control
      *> rules: [SR-13.18.63.3-2, 2014-SR-13.18.63.2-2,
      *>    2002-SR-13.16.61.2-2, 1985-SR-VI.5.15.3-3]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of value-thru-end-beyond-the-picture: the same
      *> program without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VTHRU.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC 9(2) VALUE 12.
           88  W-IN VALUE 5 THRU 12.
       PROCEDURE DIVISION.
       MAIN-P.
           IF W-IN DISPLAY "IN THE RANGE".
           STOP RUN.
