      *>--- conformance-case
      *> id: pb5085_replacing_word_absent_from_the_text
      *> rules: [2002-SR-7.1.2.2-10, 2014-SR-7.2.2.2-10]
      *> accept: [2002, 2014]
      *> files: [PB5085LD.cpy]
      *> source-format: fixed
      *>---
      *> §2002:7.1.2.2 SR10 (§2014:7.2.2.2 SR10): "Word-1 or word-2 may
      *> be any single COBOL word" but the excepted ones. XX is none of
      *> them, and the library text does not hold it.
      *> The control of pb5085-replacing-directive-indicator.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5085DC.
       PROCEDURE DIVISION.
       P1.
           COPY PB5085LD REPLACING XX BY DISPLAY.
           STOP RUN.
