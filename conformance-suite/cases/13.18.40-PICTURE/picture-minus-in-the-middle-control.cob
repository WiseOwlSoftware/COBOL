      *>--- conformance-case
      *> id: picture-minus-in-the-middle-control
      *> rules: [2002-SR-13.16.38.2-21, 2014-SR-13.18.40.2-22,
      *>    SR-13.18.40.3-25]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of picture-minus-in-the-middle: the same program
      *> without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICMIMIDC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 99-.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
