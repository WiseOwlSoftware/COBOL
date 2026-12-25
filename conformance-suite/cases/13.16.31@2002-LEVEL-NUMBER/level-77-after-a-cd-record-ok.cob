      *>--- conformance-case
      *> id: level-77-after-a-cd-record-ok
      *> rules: [2002-SR-13.16.31.2-2, 1985-SR-VI.5.7.3-2]
      *> accept: [85, 2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> The control of level-77-after-a-cd-record:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LV77CD-C.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDI FOR INPUT.
       01  CDI-REC PIC X(87).
       01  CDI-BAD PIC X(87).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
