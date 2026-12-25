      *>--- conformance-case
      *> id: word-with-a-number-sign
      *> rules: [1985-SR-IV.4.2.2.1-p1, SR-8.3.2.1-p1,
      *>    2014-SR-8.3.1.1-p1, 2002-SR-8.3.1.1-p1, 1985-SR-IV.4.1-p1]
      *> flag: {kind: syntax, at: {from: 85}, why: "the characters of a
      *>    word are in the source text"}
      *> control: word_with_an_inner_hyphen
      *> source-format: fixed
      *>---
      *> §1985:IV.4.2.2.1: the characters of a word are "selected from
      *> the set of letters, digits, and the hyphen". The later texts
      *> add the extended letters and the underscore (§2002:8.3.1.1 p1,
      *> §2014:8.3.1.1 p1, §2023:8.3.2.1 p1). The number sign is in no
      *> one of the sets.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S85WNS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  PRE#NAME          PIC X(5) VALUE "CREME".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "ACCEPTED".
           STOP RUN.
