      *>--- conformance-case
      *> id: suite14-replace-the-word-copy
      *> rules: [GR-7.2.2.5-p1, 2014-GR-7.2.1.4-p1, 2002-GR-7.1.1.4-3]
      *> flag: {kind: syntax, at: {from: 2002}, why: "the rule says what
      *>    a text-word is; pseudo-text-1 shall contain one
      *>    (§2002:7.1.3.2 SR3), so a pseudo-text-1 that is only the
      *>    word COPY breaks that syntax rule"}
      *> control: suite14-replace-the-word-copy-control
      *> source-format: fixed
      *>---
      *> §2014:7.2.1.4 p1: "A text-word is a character-string, other
      *> than a comment or the COBOL word 'COPY'"; §2002:7.1.1.4 GR3
      *> excepts the word too. §2002:7.1.3.2 SR3: "Pseudo-text-1 shall
      *> contain one or more text-words". The marked REPLACE statement
      *> has only the word COPY there.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1M0JO2Z.
       PROCEDURE DIVISION.
       MAIN-P.
<<         REPLACE ==COPY== BY ==DISPLAY==.
           DISPLAY "A".
           STOP RUN.
