      *>--- conformance-case
      *> id: pb8212_partial_word_pseudo_text
      *> rules: [FMT-7.2.3.2, 2002-FMT-7.1.2.1, 2014-FMT-7.2.2.1]
      *> accept: {from: 2002}
      *> files: [PB8212.cpy]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8212. The LEADING and TRAILING phrases print one form
      *> for each operand, == partial-word-1 == BY == partial-word-2 ==
      *> (7.1.2.1 of 2002, 7.2.2.1 of 2014, 7.2.3.2 of 2023).
      *> The two phrases as printed: LEADING takes the first name's
      *> prefix away, TRAILING changes the second name's suffix, and an
      *> empty partial-word-2 is a delimited operand too. Why it can
      *> fail: the screen of partial-word-2 takes a delimited operand
      *> for a word.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P8212.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY PB8212 REPLACING
           LEADING ==OLD-== BY ====
           TRAILING ==OLD== BY ==NEW==.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY X X-NEW.
           STOP RUN.
