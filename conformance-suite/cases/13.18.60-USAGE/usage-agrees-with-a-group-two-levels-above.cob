      *>--- conformance-case
      *> id: usage-agrees-with-a-group-two-levels-above
      *> rules: [SR-13.18.60.3-2, 2014-SR-13.18.60.2-2,
      *>    2002-SR-13.16.58.2-2, 1985-SR-VI.5.14.3-2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of usage-contradicts-a-group-two-levels-above: B
      *> has the usage of G.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M52USGC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G USAGE COMPUTATIONAL.
           05  H.
               10  A PIC 9(4).
               10  B PIC 9(4) USAGE COMPUTATIONAL.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
