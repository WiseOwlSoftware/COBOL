      *>--- conformance-case
      *> id: pb399-evaluate-more-objects-than-subjects-ok
      *> rules: [1985-SR-VI.6.13.3-5, 2002-SR-14.8.12.2-2,
      *>    2014-SR-14.9.12.2-2, SR-14.9.13.3-2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of pb399-evaluate-more-objects-than-subjects:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB399MORE-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN.
           EVALUATE WS-A WHEN 1
                   DISPLAY "MATCHED"
               WHEN OTHER
                   DISPLAY "OTHER"
           END-EVALUATE.
           STOP RUN.
