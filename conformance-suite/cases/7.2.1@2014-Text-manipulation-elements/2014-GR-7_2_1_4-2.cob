      *>--- conformance-case
      *> id: 2014-GR-7_2_1_4-2
      *> rules: [2014-GR-7.2.1.4-2, GR-7.2.2.5-2, 2002-GR-7.1.1.4-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:7.2.2.5 item 2 (§2014:7.2.1.4, §2002:7.1.1.4): a
      *> text-word may be "an alphanumeric, boolean, or national literal
      *> including the opening and closing delimiters that bound the
      *> literal".
      *> N"AB", B"10" and BX"A" are each one text-word, prefix and
      *> delimiters included, and are replaced whole. The operands AB,
      *> 10 and A match no literal: the last legs show it for each
      *> class.
      *> A compiler that takes the prefix or the content for a text-word
      *> of its own gives another value or refuses the text.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TWNB.
       REPLACE ==N"AB"== BY ==N"CD"==
           ==B"10"== BY ==B"01"==
           ==BX"A"== BY ==BX"5"==
           ==AB== BY ==ZZ== ==10== BY ==11== ==A== BY ==F==.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N1 PIC N(2) VALUE N"AB".
       01 B1 PIC 1(2) VALUE B"10".
       01 B2 PIC 1(4) VALUE BX"A".
       01 X1 PIC X(2) VALUE "AB".
       PROCEDURE DIVISION.
       MAIN-P.
           IF N1 = N"CD" DISPLAY "N REPLACED"
           ELSE DISPLAY "N NOT REPLACED".
           IF B1 = B"01" DISPLAY "B REPLACED"
           ELSE DISPLAY "B NOT REPLACED".
           IF B2 = B"0101" DISPLAY "BX REPLACED"
           ELSE DISPLAY "BX NOT REPLACED".
           DISPLAY X1.
           STOP RUN.
