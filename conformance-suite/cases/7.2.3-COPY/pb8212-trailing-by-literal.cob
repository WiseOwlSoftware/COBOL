      *>--- conformance-case
      *> id: pb8212-trailing-by-literal
      *> rules: [FMT-7.2.3.2, 2002-FMT-7.1.2.1, 2014-FMT-7.2.2.1]
      *> files: [PB8212.cpy]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8212. The LEADING and TRAILING phrases print one form
      *> for each operand, == partial-word-1 == BY == partial-word-2 ==
      *> (7.1.2.1 of 2002, 7.2.2.1 of 2014, 7.2.3.2 of 2023).
      *> A literal is written after BY. Why it can fail: the literal
      *> operand of the other phrase, literal-3 BY literal-4, is read
      *> here too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P8212.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY PB8212 REPLACING TRAILING ==OLD== BY "NEW".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY X-OLD.
           STOP RUN.
