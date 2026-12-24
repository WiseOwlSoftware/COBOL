      *>--- conformance-case
      *> id: 2014-SR-7_2_3_2-6
      *> rules: [SR-7.2.4.3-6, 2014-SR-7.2.3.2-6, 2002-SR-7.1.3.2-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: replace_partial_word_by_one_text_word
      *> source-format: fixed
      *>---
      *> §2023:7.2.4.3 SR6, §2014:7.2.3.2 SR6 and §2002:7.1.3.2 SR6:
      *> "Partial-word-2 shall consist of zero or one text-word."
      *> On the marked line it is two text-words. The control has one
      *> there.
      *> Fails if the line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REPLPW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AB-VAL PIC X(3) VALUE "ONE".
       01 CD-VAL PIC X(3) VALUE "TWO".
       PROCEDURE DIVISION.
<<     REPLACE LEADING ==QZ-== BY ==CD EF==.
       DISPLAY AB-VAL.
       STOP RUN.
