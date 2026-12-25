      *>--- conformance-case
      *> id: group_usage_bit_over_two_bit_items
      *> rules: [SR-13.18.29.3-2, 2014-SR-13.18.29.2-2,
      *>    2002-SR-13.16.27.2-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of group-usage-bit-second-item-of-usage-display:
      *> the second item has usage bit.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GUBIT2C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G GROUP-USAGE BIT.
           05  A PIC 1(4).
           05  B PIC 1(4) USAGE BIT.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
