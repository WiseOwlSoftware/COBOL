      *>--- conformance-case
      *> id: group_usage_national_over_two_national_items
      *> rules: [SR-13.18.29.3-3, 2014-SR-13.18.29.2-3,
      *>    2002-SR-13.16.27.2-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of group-usage-national-second-item-usage-display:
      *> the second item has usage national.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GUNAT2C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G GROUP-USAGE NATIONAL.
           05  A PIC N(2).
           05  B PIC 9(2) USAGE NATIONAL.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
