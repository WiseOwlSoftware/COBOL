      *>--- conformance-case
      *> id: set-false-second-condition-name-without-the-phrase-control
      *> rules: [SR-14.9.39.3-7, 2014-SR-14.9.35.2-7,
      *>    2002-SR-14.8.35.2-7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of set-false-second-condition-name-without-the-phrase:
      *> both condition-names have the phrase, and both items become 0.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETF2ND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V1 PIC 9 VALUE 1.
          88 C1 VALUE 1 WHEN SET TO FALSE 0.
       01 V2 PIC 9 VALUE 1.
          88 C2 VALUE 1.
          88 D2 VALUE 1 WHEN SET TO FALSE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           SET C1 D2 TO FALSE
           IF V1 = 0 AND V2 = 0 DISPLAY "ZERO" END-IF
           STOP RUN.
