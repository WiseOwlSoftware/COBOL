      *>--- conformance-case
      *> id: replace_partial_word_by_one_text_word
      *> rules: [SR-7.2.4.3-6, 2014-SR-7.2.3.2-6, 2002-SR-7.1.3.2-6,
      *>    SR-7.2.4.3-7, 2014-SR-7.2.3.2-7, 2002-SR-7.1.3.2-7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:7.2.4.3 SR6: partial-word-2 is "zero or one text-word",
      *> here one; SR7: neither partial word is a literal. The rules of
      *> 2014 and 2002 are the same. The control of the tests
      *> 2014-SR-7_2_3_2-6, -7 and -7-2 to -7-5.
      *> Fails if the statement is refused, or if AB-VAL is not read as
      *> CD-VAL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REPLPW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AB-VAL PIC X(3) VALUE "ONE".
       01 CD-VAL PIC X(3) VALUE "TWO".
       PROCEDURE DIVISION.
       REPLACE LEADING ==AB-== BY ==CD-==.
       DISPLAY AB-VAL.
       STOP RUN.
