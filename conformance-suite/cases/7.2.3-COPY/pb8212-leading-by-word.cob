      *>--- conformance-case
      *> id: pb8212-leading-by-word
      *> rules: [FMT-7.2.3.2, 2002-FMT-7.1.2.1, 2014-FMT-7.2.2.1]
      *> files: [PB8212.cpy]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8212. The LEADING and TRAILING phrases print one form
      *> for each operand, == partial-word-1 == BY == partial-word-2 ==
      *> (7.1.2.1 of 2002, 7.2.2.1 of 2014, 7.2.3.2 of 2023).
      *> A word is written after BY without the delimiters. Why it can
      *> fail: the word operand of the other phrase, pseudo-text-1 BY
      *> word-2, is read here too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P8212.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY PB8212 REPLACING LEADING ==OLD== BY NEW.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY NEW-X.
           STOP RUN.
