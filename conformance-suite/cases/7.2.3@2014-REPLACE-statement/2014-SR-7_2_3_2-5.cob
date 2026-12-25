      *>--- conformance-case
      *> id: 2014-SR-7_2_3_2-5
      *> rules: [2014-SR-7.2.3.2-5, 2002-SR-7.1.3.2-5, SR-7.2.4.3-5]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: replace_partial_word_of_one_text_word
      *> source-format: fixed
      *>---
      *> §2014:7.2.3.2 SR5 (§2002:7.1.3.2 SR5, §2023:7.2.4.3 SR5):
      *> "Partial-word-1 shall consist of one text-word." That of the
      *> marked line consists of none.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BAD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AB-VAL PIC X(3) VALUE "ONE".
       01 CD-VAL PIC X(3) VALUE "TWO".
       PROCEDURE DIVISION.
<<     REPLACE LEADING ==== BY ==CD==.
           DISPLAY AB-VAL.
           STOP RUN.
