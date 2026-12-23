      *>--- conformance-case
      *> id: pb8212_mixed_operands_2002
      *> rules: [2002-FMT-7.1.2.1, 2014-FMT-7.2.2.1]
      *> accept: [2002, 2014]
      *> files: [PB8212.cpy]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8212. Without LEADING or TRAILING each operand is
      *> chosen for itself: pseudo-text-1, text-1, literal-3 or word-1
      *> before BY and pseudo-text-2, text-2, literal-4 or word-2 after
      *> it (7.1.2.1 of 2002, 7.2.2.1 of 2014). 2023 removed all but
      *> pseudo-text. Why it can fail: the screen of partial-word-2
      *> reaches the other phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P8212.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY PB8212 REPLACING
           ==OLD-X== BY AAA "two" BY =="six"==
           X-OLD BY ==BBB==.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY AAA BBB.
           STOP RUN.
