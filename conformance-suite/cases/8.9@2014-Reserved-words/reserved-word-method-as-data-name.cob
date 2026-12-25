      *>--- conformance-case
      *> id: reserved-word-method-as-data-name
      *> rules: [2002-SR-8.9-T1, 2014-SR-8.9-T2, 2014-SR-8.3.1.1-1,
      *>    2002-SR-8.3.1.1-1, 2014-SR-8.3.1.1.3-p1,
      *>    2002-SR-8.3.1.1.3-p1]
      *> flag: {kind: syntax, at: [2002, 2014]}
      *> control: words_that_begin_like_reserved_words_control
      *> source-format: fixed
      *>---
      *> §2002:8.3.1.1 SR1 (§2014:8.3.1.1 SR1): "Reserved words shall
      *> not be used as user-defined words or system-names."
      *> METHOD is in the lists of §2002:8.9 and §2014:8.9 and not in
      *> that of §2023:8.9: a list taken from the later standard lacks
      *> the word.
      *> The marked line writes it as a data-name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R3E85624.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  COMMITS PIC X(4) VALUE "ONE".
       01  EXCLUSIVE-ORS PIC X(4) VALUE "TWO".
       01  B-SHIFT-LEFT PIC X(5) VALUE "THREE".
<<     01  METHOD PIC X(4) VALUE "FOUR".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "FOUR WORDS"
           STOP RUN.
