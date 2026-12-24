      *>--- conformance-case
      *> id: 2014-SR-7_2_2_2-15
      *> rules: [SR-7.2.3.3-13, 2014-SR-7.2.2.2-15, 2002-SR-7.1.2.2-16]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: copy_partial_words_of_both_phrases
      *> files: [LB9.cpy]
      *> source-format: fixed
      *>---
      *> §2023:7.2.3.3 SR13, §2014:7.2.2.2 SR15 and §2002:7.1.2.2 SR16:
      *> "An alphanumeric, boolean, or national literal shall not be
      *> specified as partial-word-1 or partial-word-2."
      *> On the marked line partial-word-2 is an alphanumeric literal.
      *> Fails if the line is accepted in silence. No word of the
      *> library text matches, so nothing else tells of the literal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     COPY LB9 REPLACING LEADING ==ZZ== BY =="BB"==.
       PROCEDURE DIVISION.
           DISPLAY AA-X
           STOP RUN.
