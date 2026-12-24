      *>--- conformance-case
      *> id: combining_character_at_the_start_of_a_word
      *> rules: [2002-GR-8.1.2.1-4]
      *> source-format: fixed
      *>---
      *> §2002:8.1.2.1 GR4b: a combining character "shall not be
      *> written as the first or last character of a user-defined
      *> word". The Hebrew point sheva, U+05B0, is one. If the
      *> compile-time character set lacks it, no word may hold it
      *> (§2002:8.3.1.1), so the data-name is illegal in every
      *> implementation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CMBBEG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ְX PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "ACCEPTED"
           STOP RUN.
