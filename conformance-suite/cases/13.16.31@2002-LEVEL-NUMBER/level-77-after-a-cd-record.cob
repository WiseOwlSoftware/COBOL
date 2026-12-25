      *>--- conformance-case
      *> id: level-77-after-a-cd-record
      *> rules: [2002-SR-13.16.31.2-2, 1985-SR-VI.5.7.3-2]
      *> flag: {kind: syntax, at: [85, 2002]}
      *> control: level-77-after-a-cd-record-ok
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:13.16.31.2 SR2: entries subordinate to a CD entry have level
      *> numbers 66, 88, or 1 through 49.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LV77CD.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDI FOR INPUT.
       01  CDI-REC PIC X(87).
<<     77  CDI-BAD PIC X(87).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
