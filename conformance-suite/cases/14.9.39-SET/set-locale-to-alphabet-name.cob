      *>--- conformance-case
      *> id: set-locale-to-alphabet-name
      *> rules: [SR-14.9.39.3-26, 2014-SR-14.9.35.2-26,
      *>    2002-SR-14.8.35.2-25]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: set-locale-to-alphabet-name-control
      *> source-format: fixed
      *> requires: [A.4.9]
      *>---
      *> §2023:14.9.39.3 SR26. The name to which the marked SET
      *> statement sets the locale is an alphabet-name; the SPECIAL-
      *> NAMES paragraph specifies it in an ALPHABET clause and in no
      *> LOCALE clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETLAN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET NAME-1 IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           IF W = 2
<<             SET LOCALE LC_ALL TO NAME-1
           END-IF
           DISPLAY "DONE".
           STOP RUN.
