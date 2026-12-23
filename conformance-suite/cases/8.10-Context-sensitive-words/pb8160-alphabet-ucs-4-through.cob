      *>--- conformance-case
      *> id: pb8160-alphabet-ucs-4-through
      *> rules: [SR-8.10-T3.28, 2002-SR-8.10-T1.52,
      *>     2014-SR-8.10-T1.74, 2014-GR-8.10-p1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8160 - the FOR NATIONAL branch of the ALPHABET
      *> clause permits UCS-4 after IS, so the word there is the coded
      *> character set and not the constant that a literal phrase
      *> begins with.
      *> §2002:8.10, §2014:8.10, §2023:8.10: "If a context-sensitive
      *> word is used where the context-sensitive word is permitted in
      *> the general format, the word is treated as a keyword;
      *> otherwise it is treated as a user-defined word".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8160V.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL-1 FOR NATIONAL IS UCS-4 THRU N"Z".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  UCS-4 CONSTANT AS N"B".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "RAN"
           STOP RUN.
