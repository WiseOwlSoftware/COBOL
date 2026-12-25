      *>--- conformance-case
      *> id: 2014-SR-7_2_2_2-13-2
      *> rules: [2014-SR-7.2.2.2-13, 2002-SR-7.1.2.2-14,
      *>    SR-7.2.3.3-11]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: copy_partial_word_1_of_one_text_word
      *> files: [LB9.cpy]
      *> source-format: fixed
      *>---
      *> §2014:7.2.2.2 SR13 (§2002:7.1.2.2 SR14, §2023:7.2.3.3 SR11):
      *> "Partial-word-1 shall consist of one text-word." That of the
      *> marked line consists of none.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     COPY LB9 REPLACING LEADING ==== BY ==CC==.
       PROCEDURE DIVISION.
           DISPLAY "TEXT"
           STOP RUN.
