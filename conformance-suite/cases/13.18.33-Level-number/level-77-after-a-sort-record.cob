      *>--- conformance-case
      *> id: level-77-after-a-sort-record
      *> rules: [2002-SR-13.16.31.2-2, 2014-SR-13.18.33.2-2,
      *>    SR-13.18.33.3-2, 1985-SR-VI.5.7.3-2]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: level-77-after-a-sort-record-ok
      *> source-format: fixed
      *>---
      *> §2023:13.18.33.3 SR2: entries subordinate to an SD entry have level
      *> numbers 66, 88, or 1 through 49.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LV77SD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S ASSIGN TO "lv77sd.srt".
       DATA DIVISION.
       FILE SECTION.
       SD  S.
       01  S-REC PIC X(10).
<<     77  S-BAD PIC X(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
