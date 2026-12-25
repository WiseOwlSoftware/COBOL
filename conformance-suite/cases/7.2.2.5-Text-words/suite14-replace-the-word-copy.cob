      *>--- conformance-case
      *> id: suite14-replace-the-word-copy
      *> rules: [GR-7.2.2.5-p1, 2014-GR-7.2.1.4-p1, SR-7.2.4.3-3,
      *>    2014-SR-7.2.3.2-3, 2002-SR-7.1.3.2-3,
      *>    2002-GR-7.1.1.4-3]
      *> flag: {kind: syntax, at: {from: 2002},
      *>    why: "Syntax rule 3 of the REPLACE statement"}
      *> control: replace_a_word_by_display
      *> source-format: fixed
      *>---
      *> §2023:7.2.2.5 (§2014:7.2.1.4; §2002:7.1.1.4 item 3): "A
      *> text-word is a character-string, other than a comment or the
      *> COBOL word 'COPY'". §2023:7.2.4.3 SR3 (§2014:7.2.3.2 SR3,
      *> §2002:7.1.3.2 SR3): "Pseudo-text-1 shall contain one or more
      *> text-words". COPY is not a text-word, so pseudo-text-1 on the
      *> marked line has none.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1M0JO2Z.
       PROCEDURE DIVISION.
       MAIN-P.
<<         REPLACE ==COPY== BY ==DISPLAY==.
           DISPLAY "A".
           STOP RUN.
