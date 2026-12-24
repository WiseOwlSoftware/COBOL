      *>--- conformance-case
      *> id: basic_digits_hyphen_and_underscore_in_words
      *> rules: [2002-GR-C.2.1-T1.25, 2002-GR-C.2.2-p1, 2002-SR-C-p3]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:C p3: the repertoire "includes the basic letters,
      *> basic digits, and basic hyphen and underscore";
      *> §2002:C.2.1 lists the digits 0030 to 0039 and §2002:C.2.2
      *> the hyphen and the underscore. Every implementation has
      *> these characters; the other digits of the row are extended
      *> letters, whose presence is the implementor's
      *> (§2002:8.1.2.1 GR4a).
      *> Ten data-names differ only in their digit, one word begins
      *> with a digit, and three names differ only in where they
      *> have a hyphen and an underscore. Each item is its own: the
      *> digits 0 to 9 in order, then 7 and H U M.
      *> Fails if one of the characters is refused in a word, or if
      *> two of the words are taken for one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WORDCHR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ITEM0 PIC X VALUE "0".
       01  ITEM1 PIC X VALUE "1".
       01  ITEM2 PIC X VALUE "2".
       01  ITEM3 PIC X VALUE "3".
       01  ITEM4 PIC X VALUE "4".
       01  ITEM5 PIC X VALUE "5".
       01  ITEM6 PIC X VALUE "6".
       01  ITEM7 PIC X VALUE "7".
       01  ITEM8 PIC X VALUE "8".
       01  ITEM9 PIC X VALUE "9".
       01  7TH-ITEM PIC X VALUE "7".
       01  T-A-B PIC X VALUE "H".
       01  T_A_B PIC X VALUE "U".
       01  T-A_B PIC X VALUE "M".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY ITEM0 ITEM1 ITEM2 ITEM3 ITEM4
                   ITEM5 ITEM6 ITEM7 ITEM8 ITEM9
           DISPLAY 7TH-ITEM
           DISPLAY T-A-B T_A_B T-A_B
           STOP RUN.
