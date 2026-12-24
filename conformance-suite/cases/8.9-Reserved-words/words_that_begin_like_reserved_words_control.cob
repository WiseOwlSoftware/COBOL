      *>--- conformance-case
      *> id: words_that_begin_like_reserved_words_control
      *> rules: [SR-8.9-p1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:8.9: "The following is the list of reserved words".
      *> §2023:8.3.2.1 SR1: "Reserved words shall not be used as
      *> user-defined words or system-names."
      *> The control of the refusals of four words of the list as
      *> data-names: each data-name here only begins like such a word,
      *> and is in no list.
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
