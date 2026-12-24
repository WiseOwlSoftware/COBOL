      *>--- conformance-case
      *> id: suite14-combining-character-word-too-long
      *> rules: [2014-GR-8.1.2.1-4]
      *> requires: [A.4.6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.1.2.1 GR4 d: "the base character and each combining
      *> character are treated as separate characters in determining
      *> the length of a user-defined word."
      *> The data-name has 29 letters A, the letter U+0915, the
      *> combining character U+093E and a letter B: 32 characters, one
      *> too many (§2014:8.3.1.1 allows 31). Counted with its base
      *> character as one, it would have 31.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W5ABE8FC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  AAAAAAAAAAAAAAAAAAAAAAAAAAAAAकाB PIC X VALUE "k".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY AAAAAAAAAAAAAAAAAAAAAAAAAAAAAकाB
           STOP RUN.
