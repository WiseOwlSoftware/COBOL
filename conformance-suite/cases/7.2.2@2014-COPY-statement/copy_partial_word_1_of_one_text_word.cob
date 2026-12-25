      *>--- conformance-case
      *> id: copy_partial_word_1_of_one_text_word
      *> rules: [2014-SR-7.2.2.2-13, 2002-SR-7.1.2.2-14,
      *>    SR-7.2.3.3-11]
      *> accept: {from: 2002}
      *> files: [LB9.cpy]
      *> source-format: fixed
      *>---
      *> §2014:7.2.2.2 SR13 (§2002:7.1.2.2 SR14, §2023:7.2.3.3 SR11):
      *> partial-word-1 is one text-word.
      *> The control of 2014-SR-7_2_2_2-13-2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPPW1ONE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY LB9 REPLACING LEADING ==AA== BY ==CC==.
       PROCEDURE DIVISION.
           DISPLAY "TEXT"
           STOP RUN.
