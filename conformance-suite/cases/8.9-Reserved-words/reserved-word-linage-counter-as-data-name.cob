      *>--- conformance-case
      *> id: reserved-word-linage-counter-as-data-name
      *> rules: [SR-8.9-p1, 1985-SR-IV.8-T1, 2002-SR-8.9-T1,
      *>    2014-SR-8.9-T2, SR-8.3.2.1-1, 2014-SR-8.3.1.1-1,
      *>    2002-SR-8.3.1.1-1, 2014-SR-8.3.1.1.3-p1,
      *>    2002-SR-8.3.1.1.3-p1, SR-8.3.2.4.1-p1]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: words_that_begin_like_reserved_words_control
      *> source-format: fixed
      *>---
      *> §2023:8.3.2.1 SR1 (§2002:8.3.1.1 SR1, §2014:8.3.1.1 SR1):
      *> "Reserved words shall not be used as user-defined words or
      *> system-names." §1985:IV.4.2.2.1.3 p1: they "must not appear in
      *> the programs as user-defined words or system-names".
      *> LINAGE-COUNTER, the name of a counter that no program
      *> declares, is in the lists of §1985:IV.8, §2002:8.9, §2014:8.9
      *> and §2023:8.9.
      *> The marked line writes it as a data-name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R3E85624.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  COMMITS PIC X(4) VALUE "ONE".
       01  EXCLUSIVE-ORS PIC X(4) VALUE "TWO".
       01  B-SHIFT-LEFT PIC X(5) VALUE "THREE".
<<     01  LINAGE-COUNTER PIC X(4) VALUE "FOUR".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "FOUR WORDS"
           STOP RUN.
