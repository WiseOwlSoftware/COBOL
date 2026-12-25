      *>--- conformance-case
      *> id: numeric-value-of-symbolic-character
      *> rules: [SR-8.3.3.6.3-1, 2014-SR-8.3.1.2.5.2-1,
      *>    2002-SR-8.3.1.2.5.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: numeric-value-of-symbolic-character-control
      *> source-format: fixed
      *>---
      *> §2023:8.3.3.6.3 SR1a: "If the literal is restricted to a
      *> numeric literal, the only figurative constant permitted is
      *> ZERO (ZEROS, ZEROES) without the ALL phrase." The literal of
      *> the VALUE clause of a numeric item is so restricted
      *> (§2023:13.18.63.3 SR2). Here it is a symbolic-character,
      *> though the character it stands for is a digit.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. X5VALS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET DIGITS-ONLY IS "7"
           SYMBOLIC CHARACTERS SEVEN IS 1 IN DIGITS-ONLY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 V PIC 9(3) VALUE SEVEN.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK".
           STOP RUN.
