      *>--- conformance-case
      *> id: 2002-SR-C-p1
      *> rules: [2002-SR-C-p1, 2014-SR-B.1-p1, 2002-SR-C-p3,
      *>    2014-SR-B.1-p3, 2002-SR-8.3.1.1.1-p5, 2014-SR-8.3.1.1.1-p5]
      *> accept: [2002, 2014]
      *> requires: [A.4.6]
      *> source-format: fixed
      *>---
      *> §2002:C p1: "This annex presents the repertoire of characters
      *> permitted in user-defined words. The characters include the
      *> letters, ideographic and syllabic characters, digits,
      *> modifiers, and combining marks". One data-name of each kind
      *> names its item: Latin and Greek letters, CJK ideographs,
      *> Hiragana, the digit U+0663, the modifier letter U+02B0 and
      *> the Hebrew point U+05B7. A compiler that refuses one of the
      *> kinds in a word fails. The single characters are in the tests
      *> of C.2.1.
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. ANNEXC.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 ÉΩ   PIC X(12) VALUE "LETTERS".
000510 01 漢字   PIC X(12) VALUE "IDEOGRAPHIC".
000520 01 かな   PIC X(12) VALUE "SYLLABIC".
000530 01 A٣B  PIC X(12) VALUE "DIGIT".
000540 01 AʰB  PIC X(12) VALUE "MODIFIER".
000550 01 אַב  PIC X(12) VALUE "COMBINING".
000600 PROCEDURE DIVISION.
000700     DISPLAY ÉΩ
000710     DISPLAY 漢字
000720     DISPLAY かな
000730     DISPLAY A٣B
000740     DISPLAY AʰB
000750     DISPLAY אַב
000800     STOP RUN.
