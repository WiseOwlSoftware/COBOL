      *>--- conformance-case
      *> id: replace_partial_word_of_one_text_word
      *> rules: [SR-7.2.4.3-5, 2014-SR-7.2.3.2-5, 2002-SR-7.1.3.2-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:7.2.4.3 SR5 (§2014:7.2.3.2 SR5, §2002:7.1.3.2 SR5):
      *> partial-word-1 is one text-word.
      *> The control of replace-partial-word-1-of-two-text-words.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REPLP1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AB-VAL PIC X(3) VALUE "ONE".
       01 CD-VAL PIC X(3) VALUE "TWO".
       PROCEDURE DIVISION.
       REPLACE LEADING ==AB== BY ==CD==.
           DISPLAY AB-VAL.
           STOP RUN.
