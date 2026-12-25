      *>--- conformance-case
      *> id: reserved-word-than-as-data-name
      *> rules: [SR-8.9-p1, 1985-SR-IV.8-T1, 2002-SR-8.9-T1,
      *>    2014-SR-8.9-T2, SR-8.3.2.1-1, 2014-SR-8.3.1.1-1,
      *>    2002-SR-8.3.1.1-1, 2014-SR-8.3.1.1.3-p1,
      *>    2002-SR-8.3.1.1.3-p1, SR-8.3.2.4.1-p1]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: words_that_begin_like_reserved_words_control
      *> source-format: fixed
      *>---
      *> §2023:8.3.2.4.1 p1: the words of the list "are reserved for use
      *> as keywords, optional words, or special-character words", and
      *> "Reserved words shall not be used as system-names or user-defined
      *> words." THAN is an optional word: every format that has it lets
      *> it be left out (GREATER THAN, LESS THAN). It is in the lists of
      *> §1985:IV.8, §2002:8.9, §2014:8.9 and §2023:8.9. The marked line
      *> writes it as a data-name.
      *> Fails if only the words that a format requires are reserved.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R3E8THAN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  COMMITS PIC X(4) VALUE "ONE".
       01  EXCLUSIVE-ORS PIC X(4) VALUE "TWO".
       01  B-SHIFT-LEFT PIC X(5) VALUE "THREE".
<<     01  THAN PIC X(4) VALUE "FOUR".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "FOUR WORDS"
           STOP RUN.
