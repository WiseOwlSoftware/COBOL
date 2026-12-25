      *>--- conformance-case
      *> id: suite14_basic_characters_in_user_words
      *> rules: [SR-B.1-p2, 2002-SR-C-p3, 2014-SR-B.1-p3,
      *>    2002-GR-C.2.1-T1.1, 2014-GR-B.3.1-T1.1, 2014-GR-C.2-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:B.1 p3: "The repertoire includes the basic letters,
      *> basic digits, and basic hyphen and underscore; these are the
      *> basic characters of the COBOL character repertoire that are
      *> permitted in user-defined words."
      *> Every basic letter, digit, the hyphen and the underscore
      *> stands in a data-name. The Latin row of the table
      *> (§2014:B.3.1) begins with 0041-005A and 0061-007A, the basic
      *> letters. Whether its further characters may be written
      *> depends on the implementor's compile-time character set
      *> (§2014:8.1.2.1 GR4 a), so no portable program writes one. The
      *> names are declared in capitals and referenced in small
      *> letters, which are the same letters in a word.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14BASCH.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ABCDEFGHIJKLMNOPQRSTUVWXYZ PIC X(7) VALUE "LETTERS".
       01 A0123456789 PIC X(6) VALUE "DIGITS".
       01 A-B_C PIC X(21) VALUE "HYPHEN AND UNDERSCORE".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY abcdefghijklmnopqrstuvwxyz
           DISPLAY a0123456789
           DISPLAY a-b_c
           STOP RUN.
