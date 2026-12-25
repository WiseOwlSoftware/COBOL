      *>--- conformance-case
      *> id: pb9740_word_that_opens_the_next_clause
      *> rules: [FMT-12.3.7.2, 2014-FMT-12.3.6.1, 2002-FMT-12.2.6.1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:12.3.7.2: a LOCALE clause with an external-locale-name,
      *> a word, after an ALPHABET clause that ends in a literal or in
      *> LOCALE (kb/Work PB9740).
      *> A word that spells a device-name is the operand it is declared
      *> as: CONSOLE is a constant-name (§2023:13.10.3 SR2) and SYSIN a
      *> locale-name. The alphabet A3 orders B, A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9740A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET A1 "ZYX"
           LOCALE L1 IS EN-US
           LOCALE L2 EN-US.
       PROCEDURE DIVISION.
       MAIN-P.
           SET LOCALE LC_ALL TO L1
           SET LOCALE LC_ALL TO L2
           DISPLAY "A"
           CALL "PB9740B"
           STOP RUN.
       END PROGRAM PB9740A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9740B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET A3 "B" CONSOLE
           ALPHABET A4 LOCALE SYSIN
           ALPHABET A5 LOCALE
           LOCALE SYSIN IS EN-US.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  CONSOLE CONSTANT AS "A".
       01  T VALUE "CAB".
           05  E PIC X OCCURS 3.
       PROCEDURE DIVISION.
       MAIN-P.
           SORT E ON ASCENDING KEY E COLLATING SEQUENCE IS A3
           DISPLAY T
           SET LOCALE LC_ALL TO SYSIN
           DISPLAY "B"
           GOBACK.
       END PROGRAM PB9740B.
