      *>--- conformance-case
      *> id: pb555-set-false-no-phrase-control
      *> rules: [GR-13.18.63.4-20, SR-14.9.39.3-7, 2014-SR-14.9.35.2-7,
      *>    2002-SR-14.8.35.2-7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of pb555-set-false-no-phrase: the VALUE clause of the
      *> condition-name has the FALSE phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGPB555C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CV PIC 9 VALUE 1.
          88 CN VALUE 1 FALSE 0.
       PROCEDURE DIVISION.
           SET CN TO FALSE.
           IF CV = 0 DISPLAY "ZERO".
           STOP RUN.
