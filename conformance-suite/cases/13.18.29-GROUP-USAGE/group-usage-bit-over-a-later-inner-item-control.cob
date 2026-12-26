      *>--- conformance-case
      *> id: group-usage-bit-over-a-later-inner-item-control
      *> rules: [SR-13.18.29.3-2, 2014-SR-13.18.29.2-2,
      *>    2002-SR-13.16.27.2-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of group-usage-bit-over-a-later-inner-item:
      *> C is of usage bit.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GUBITINC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G GROUP-USAGE BIT.
           05  A PIC 1(2).
           05  S.
               10  B PIC 1.
               10  C PIC 1(4) USAGE BIT.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
