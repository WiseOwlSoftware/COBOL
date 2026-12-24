      *>--- conformance-case
      *> id: 2014-SR-7_2_3_2-7-2
      *> rules: [SR-7.2.4.3-7, 2014-SR-7.2.3.2-7, 2002-SR-7.1.3.2-7]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: replace_partial_word_by_one_text_word
      *> source-format: fixed
      *>---
      *> §2023:7.2.4.3 SR7, §2014:7.2.3.2 SR7 and §2002:7.1.3.2 SR7: "An
      *> alphanumeric, boolean, or national literal shall not be
      *> specified as partial-word-1 or partial-word-2."
      *> On the marked line partial-word-2 is an alphanumeric literal.
      *> Fails if the line is accepted in silence. No word of the text
      *> matches, so nothing else tells of the literal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REPLPW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AB-VAL PIC X(3) VALUE "ONE".
       01 CD-VAL PIC X(3) VALUE "TWO".
       PROCEDURE DIVISION.
<<     REPLACE LEADING ==QZ-== BY =="CD"==.
       DISPLAY AB-VAL.
       STOP RUN.
