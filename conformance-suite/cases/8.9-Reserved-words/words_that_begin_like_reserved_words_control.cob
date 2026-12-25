      *>--- conformance-case
      *> id: words_that_begin_like_reserved_words_control
      *> rules: [SR-8.9-p1, 1985-SR-IV.8-T1, 1985-SR-IV.8-T2,
      *>    2002-SR-8.9-T1, 2014-SR-8.9-T1, 2014-SR-8.9-T2,
      *>    2014-SR-8.9-T3]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §2023:8.3.2.1 SR1 (§2002:8.3.1.1 SR1, §2014:8.3.1.1 SR1):
      *> "Reserved words shall not be used as user-defined words or
      *> system-names." §1985:IV.4.2.2.1.3 p1: they "must not appear
      *> in the programs as user-defined words or system-names".
      *> The control of the refusals of reserved words as data-names:
      *> each data-name here only begins like such a word, and is in
      *> none of the lists of §1985:IV.8, §2002:8.9, §2014:8.9 and
      *> §2023:8.9.
      *> Fails if one of the four words is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A1RESWD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  COMMITS PIC X(4) VALUE "ONE".
       01  EXCLUSIVE-ORS PIC X(4) VALUE "TWO".
       01  B-SHIFT-LEFT PIC X(5) VALUE "THREE".
       01  DIVIDER PIC X(4) VALUE "FOUR".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "FOUR WORDS"
           STOP RUN.
