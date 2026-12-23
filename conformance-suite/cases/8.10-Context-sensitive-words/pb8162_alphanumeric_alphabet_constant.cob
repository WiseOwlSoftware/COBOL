      *>--- conformance-case
      *> id: pb8162_alphanumeric_alphabet_constant
      *> rules: [SR-8.10-T3.31, 2002-SR-8.10-T1.55,
      *>     2014-SR-8.10-T1.77, SR-8.10-T4.1, 2002-SR-8.10-T1.56,
      *>     2014-SR-8.10-T1.78, SR-8.10-T3.28, 2002-SR-8.10-T1.52,
      *>     2014-SR-8.10-T1.74]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8162 - constants with the names of the national
      *> coded character sets in alphabets of the alphanumeric branch,
      *> whose format prints none of the three, so each is literal-1
      *> (§2002:13.9.2 SR2, §2014:13.10.2 SR2, §2023:13.10.3 SR2).
      *> UTF-8 is B, the first character of the program collating
      *> sequence, so B is less than A.
      *> §2002:8.10, §2014:8.10, §2023:8.10: "If a context-sensitive
      *> word is used where the context-sensitive word is permitted in
      *> the general format, the word is treated as a keyword;
      *> otherwise it is treated as a user-defined word".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8162A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS AL-1.
       SPECIAL-NAMES.
           ALPHABET AL-1 IS UTF-8
           ALPHABET AL-2 FOR ALPHANUMERIC IS UTF-16
           ALPHABET AL-3 IS UCS-4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  UTF-8 CONSTANT AS "B".
       01  UTF-16 CONSTANT AS "C".
       01  UCS-4 CONSTANT AS "D".
       01  X-A PIC X VALUE "A".
       01  X-B PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-P.
           IF X-B < X-A DISPLAY "B FIRST" ELSE DISPLAY "A FIRST".
           STOP RUN.
