      *>--- conformance-case
      *> id: reserved-word-commit-as-data-name
      *> rules: [SR-8.9-p1, SR-8.3.2.1-1, SR-8.3.2.4.1-p1]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: words_that_begin_like_reserved_words_control
      *> source-format: fixed
      *>---
      *> §2023:8.9: "The following is the list of reserved words".
      *> §2023:8.3.2.1 SR1: "Reserved words shall not be used as
      *> user-defined words or system-names." COMMIT is in the list of
      *> 2023 and not in that of 2014 (§2014:8.9). The marked line
      *> writes it as a data-name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R5A689FD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  COMMIT PIC X(4) VALUE "ONE".
       01  EXCLUSIVE-ORS PIC X(4) VALUE "TWO".
       01  B-SHIFT-LEFT PIC X(5) VALUE "THREE".
       01  DIVIDER PIC X(4) VALUE "FOUR".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "FOUR WORDS"
           STOP RUN.
