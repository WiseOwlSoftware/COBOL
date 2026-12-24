      *>--- conformance-case
      *> id: suite14_alphabet_of_a_named_locale
      *> rules: [SR-12.3.7.3-24, 2002-SR-12.2.6.2-21,
      *>    2014-SR-12.3.6.2-24,
      *>    DOC-A.4.9-10]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2014:12.3.6.2 SR24: "Locale-name-2 shall be a locale-name
      *> defined by the LOCALE clause."
      *> LX, which the ALPHABET clause names, is defined by the LOCALE
      *> clause after it. The order the locale gives two different
      *> values is its own, so the program compares equal ones: they
      *> are equal in every locale, and neither is less.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14ALLOC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS AL.
       SPECIAL-NAMES.
           ALPHABET AL FOR ALPHANUMERIC IS LOCALE LX
           LOCALE LX IS SUITE-LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(5) VALUE "HELLO".
       01 B PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-P.
           IF A = B DISPLAY "EQUAL" ELSE DISPLAY "NOT EQUAL" END-IF
           IF A < B DISPLAY "LESS" ELSE DISPLAY "NOT LESS" END-IF
           STOP RUN.
