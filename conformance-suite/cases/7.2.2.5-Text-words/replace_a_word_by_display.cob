      *>--- conformance-case
      *> id: replace_a_word_by_display
      *> rules: [GR-7.2.2.5-p1, 2014-GR-7.2.1.4-p1, SR-7.2.4.3-3,
      *>    2014-SR-7.2.3.2-3, 2002-SR-7.1.3.2-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:7.2.2.5 (§2014:7.2.1.4): "A text-word is a
      *> character-string, other than a comment or the COBOL word
      *> 'COPY'". SHOW is a text-word, and it is replaced.
      *> The control of suite14-replace-the-word-copy.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPLWORD.
       PROCEDURE DIVISION.
       MAIN-P.
           REPLACE ==SHOW== BY ==DISPLAY==.
           SHOW "A".
           STOP RUN.
