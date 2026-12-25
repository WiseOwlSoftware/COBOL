      *>--- conformance-case
      *> id: word_with_an_inner_hyphen
      *> rules: [1985-SR-IV.4.2.2.1-p1, SR-8.3.2.1-p1,
      *>    2014-SR-8.3.1.1-p1, 2002-SR-8.3.1.1-p1]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §1985:IV.4.2.2.1: the characters of a word are "selected from
      *> the set of letters, digits, and the hyphen", and "Each
      *> lowercase letter is considered to be equivalent to its
      *> corresponding uppercase letter". The later texts keep both
      *> (§2023:8.3.2.1 p1, §2023:8.1.3.2).
      *> The control of the tests that put a hyphen, an underscore or
      *> another character where it may not stand. The words hold
      *> letters, digits and inner hyphens, and each is referenced in
      *> the other case.
      *> Fails if the case makes another word: PRE-NAME is undefined.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S85WRD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  Pre-Name          PIC X(5) VALUE "CREME".
       01  2-parts--of-3     PIC X(3) VALUE "TWO".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY pRE-nAME.
           DISPLAY 2-PARTS--OF-3.
           STOP RUN.
