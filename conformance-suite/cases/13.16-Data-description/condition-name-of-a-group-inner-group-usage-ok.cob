      *>--- conformance-case
      *> id: condition-name-of-a-group-inner-group-usage-ok
      *> rules: [2002-SR-13.14.2-22, 2014-SR-13.16.2-24, SR-13.16.3-24,
      *>    1985-GR-VI.5.3.4-2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of condition-name-of-a-group-inner-group-usage:
      *> the item of the inner group has usage DISPLAY.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CNINNERC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
       88  G-COND VALUE "AB".
           05  X PIC X(2) VALUE "CD".
           05  H.
               10  Y PIC 9(4) USAGE DISPLAY VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
