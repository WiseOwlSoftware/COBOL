      *>--- conformance-case
      *> id: pb5085-replacing-directive-indicator
      *> rules: [2002-SR-7.1.2.2-10, 2014-SR-7.2.2.2-10]
      *> flag: {kind: syntax, at: [2002, 2014]}
      *> control: pb5085_replacing_word_absent_from_the_text
      *> files: [PB5085LD.cpy]
      *> source-format: fixed
      *>---
      *> §2002:7.1.2.2 SR10 (§2014:7.2.2.2 SR10 without the floating
      *> debug indicator): "Word-1 or word-2 may be any single COBOL
      *> word except 'COPY', the compiler directive indicator, the
      *> floating debug indicator, or the comment indicator." The
      *> REPLACING phrase of the marked line names the compiler
      *> directive indicator as word-1.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5085DI.
       PROCEDURE DIVISION.
       P1.
<<         COPY PB5085LD REPLACING >> BY DISPLAY.
           STOP RUN.
