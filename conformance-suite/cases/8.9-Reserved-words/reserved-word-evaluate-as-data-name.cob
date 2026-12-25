      *>--- conformance-case
      *> id: reserved-word-evaluate-as-data-name
      *> rules: [SR-8.9-p1, 1985-SR-IV.8-T1, 2002-SR-8.9-T1,
      *>    2014-SR-8.9-T1]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: words_that_begin_like_reserved_words_control
      *> source-format: fixed
      *>---
      *> §2023:8.3.2.1 SR1 (§2002:8.3.1.1 SR1, §2014:8.3.1.1 SR1):
      *> "Reserved words shall not be used as user-defined words or
      *> system-names." §1985:IV.4.2.2.1.3 p1: they "must not appear in
      *> the programs as user-defined words or system-names".
      *> EVALUATE is in the lists of §1985:IV.8, §2002:8.9, §2014:8.9
      *> and §2023:8.9. The standard of 1985 added it (§1985:B.2.2 item
      *> 39), so a list taken from the standard before it lacks the
      *> word.
      *> The marked line writes it as a data-name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R3E85624.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  COMMITS PIC X(4) VALUE "ONE".
       01  EXCLUSIVE-ORS PIC X(4) VALUE "TWO".
       01  B-SHIFT-LEFT PIC X(5) VALUE "THREE".
<<     01  EVALUATE PIC X(4) VALUE "FOUR".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "FOUR WORDS"
           STOP RUN.
