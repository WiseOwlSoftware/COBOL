      *>--- conformance-case
      *> id: alphabet_words_in_and_outside_the_clause
      *> rules: [2002-SR-8.10-T1.52, 2002-SR-8.10-T1.55,
      *>    2002-SR-8.10-T1.56, 2014-SR-8.10-T1.74, 2014-SR-8.10-T1.77,
      *>    2014-SR-8.10-T1.78, SR-8.10-T3.28, SR-8.10-T3.31,
      *>    SR-8.10-T4.1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.10 (§2002:8.10, §2014:8.10): "If a context-sensitive
      *> word is used where the context-sensitive word is permitted in
      *> the general format, the word is treated as a keyword;
      *> otherwise it is treated as a user-defined word".
      *> UCS-4, UTF-8 and UTF-16 are keywords in the ALPHABET clause
      *> and the names of data items in the rest of the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8ALPW.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET FOUR-A FOR NATIONAL IS UCS-4
           ALPHABET EIGHT-A FOR NATIONAL IS UTF-8
           ALPHABET SIXTEEN-A FOR NATIONAL IS UTF-16.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  UCS-4 PIC X(5) VALUE "UCS-4".
       01  UTF-8 PIC X(5) VALUE "UTF-8".
       01  UTF-16 PIC X(6) VALUE "UTF-16".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY UCS-4
           DISPLAY UTF-8
           DISPLAY UTF-16
           STOP RUN.
