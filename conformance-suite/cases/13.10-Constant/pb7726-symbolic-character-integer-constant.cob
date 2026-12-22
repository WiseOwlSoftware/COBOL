      *>--- conformance-case
      *> id: pb7726-symbolic-character-integer-constant
      *> rules: [SR-13.10.3-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> Only an integer constant-name specifies an integer position
      *> (§2002:13.9.2 SR2, §2014:13.10.2 SR2, §2023:13.10.3 SR2).
      *> (kb/Work PB7726)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7726CM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SC IS K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K CONSTANT AS "A".
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
