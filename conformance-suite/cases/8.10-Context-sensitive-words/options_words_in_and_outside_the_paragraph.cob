      *>--- conformance-case
      *> id: options_words_in_and_outside_the_paragraph
      *> rules: [2014-SR-8.10-T1.1, 2014-SR-8.10-T1.65,
      *>    2014-SR-8.10-T1.18, 2014-SR-8.10-T1.32, 2014-SR-8.10-T1.59,
      *>    2014-SR-8.10-T1.45, SR-8.10-T1.4, SR-8.10-T3.18,
      *>    SR-8.10-T1.25, SR-8.10-T2.13, SR-8.10-T3.11, SR-8.10-T2.27]
      *> accept: {from: 2014}
      *> requires: [A.3-3, A.3-10]
      *> source-format: fixed
      *>---
      *> §2023:8.10 (§2014:8.10): "If a context-sensitive word is used
      *> where the context-sensitive word is permitted in the general
      *> format, the word is treated as a keyword; otherwise it is
      *> treated as a user-defined word".
      *> The words are keywords in the OPTIONS paragraph and the names
      *> of data items in the rest of the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8OPTW.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL
           ENTRY-CONVENTION IS SUITE-ENTRY-CONVENTION
           INTERMEDIATE ROUNDING IS NEAREST-EVEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ARITHMETIC PIC X(10) VALUE "ARITHMETIC".
       01  STANDARD-DECIMAL PIC X(16) VALUE "STANDARD-DECIMAL".
       01  ENTRY-CONVENTION PIC X(16) VALUE "ENTRY-CONVENTION".
       01  INTERMEDIATE PIC X(12) VALUE "INTERMEDIATE".
       01  ROUNDING PIC X(8) VALUE "ROUNDING".
       01  NEAREST-EVEN PIC X(12) VALUE "NEAREST-EVEN".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY ARITHMETIC
           DISPLAY STANDARD-DECIMAL
           DISPLAY ENTRY-CONVENTION
           DISPLAY INTERMEDIATE
           DISPLAY ROUNDING
           DISPLAY NEAREST-EVEN
           STOP RUN.
