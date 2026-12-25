      *>--- conformance-case
      *> id: r85-evaluate-fewer-objects-in-a-later-when-control
      *> rules: [1985-SR-VI.6.13.3-5, 2002-SR-14.8.12.2-2,
      *>    2014-SR-14.9.12.2-2, SR-14.9.13.3-2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of r85-evaluate-fewer-objects-in-a-later-when: each
      *> WHEN phrase has two objects.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85EVLWC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9 VALUE 1.
       01  B PIC 9 VALUE 9.
       PROCEDURE DIVISION.
       P1.
           EVALUATE A ALSO B
               WHEN 2 ALSO 9 DISPLAY "FIRST"
               WHEN 1 ALSO 9 DISPLAY "SECOND"
               WHEN OTHER DISPLAY "OTHER"
           END-EVALUATE.
           STOP RUN.
