      *>--- conformance-case
      *> id: 2014-SR-14_9_16_2-1-3-ok
      *> rules: [2002-SR-14.8.16.2-1, 2014-SR-14.9.16.2-1,
      *>    SR-14.9.17.3-1, 1985-SR-VI.6.15.3-1]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-14_9_16_2-1-3: identifier-1 is the
      *> elementary item of the group, a numeric integer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR1GR-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SEL.
           02 SEL-D PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       MAIN-P.
           GO TO P1 P2 DEPENDING ON SEL-D.
           DISPLAY "FELL".
           STOP RUN.
       P1.
           DISPLAY "P1".
           STOP RUN.
       P2.
           DISPLAY "P2".
           STOP RUN.
