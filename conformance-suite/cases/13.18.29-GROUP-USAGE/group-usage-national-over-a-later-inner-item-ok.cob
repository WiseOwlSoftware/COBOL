      *>--- conformance-case
      *> id: group-usage-national-over-a-later-inner-item-ok
      *> rules: [2002-SR-13.16.27.2-3, 2014-SR-13.18.29.2-3,
      *>    SR-13.18.29.3-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of group-usage-national-over-a-later-inner-item: C
      *> is of usage national.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GUNLATER-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G GROUP-USAGE NATIONAL.
           05  A PIC N(2).
           05  S.
               10  B PIC N.
               10  C PIC 9(2) USAGE NATIONAL.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
