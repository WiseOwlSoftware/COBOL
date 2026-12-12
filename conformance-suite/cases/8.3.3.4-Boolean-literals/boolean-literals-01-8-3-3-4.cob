      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: l1c02_boolean_literal_forms
      *> rules: [FMT-8.3.3.4.2]
      *> accept: [2014]
      *> portable: unverified
      *>---
      *> ISO §2023:8.3.3.4.2 FMT — all four boolean literal spellings, both
      *> delimiters of Format 1 and Format 2, with and without content.
      *> Rule (general format): Format 1 (boolean)
      *>   B"[boolean-character-1] ..." | B'[boolean-character-1] ...'
      *> Format 2 (hexadecimal-boolean)
      *>   BX"[hexadecimal-digit-1] ..." | BX'[hexadecimal-digit-1] ...'
      *> The character sequence is OPTIONAL under both delimiters.
      *> cite.py OK lines:
      *>  OK §2023:8.3.3.4.2 (General format) Format 2 (hexadecimal-boolean)
      *>  OK §2023:8.3.3.4.4 GR1 The separators that delimit the boolean
      *>     literal are not included in the value of the boolean
      *>     literal.
      *>  OK §2023:8.3.3.4.4 GR3 If Boolean-character-1 is specified, the
      *>     value of a boolean literal is the value of the sequence of
      *>     occurrences of boolean-character-1.
      *>  OK §2023:8.3.3.4.4 GR4 If boolean-character-1 is not specified, the
      *>     literal is a zero-length literal.
      *>  OK §2023:8.3.3.4.4 GR5 Each hexadecimal digit has the following
      *>     boolean equivalent value ...
      *>  OK §2023:8.3.3.4.4 GR6 ... replacing the leading BX" separator with
      *>     the B" separator.
      *>  OK §2023:8.3.3.4.4 GR7 If hexadecimal-digit-1 is not specified, the
      *>     literal is a zero-length literal.
      *>  OK §2023:8.3.3.1 The hexadecimal digits are the basic digits '0'
      *>     through '9' and the basic letters 'A' through 'F'.
      *>  OK §2023:14.9.25.4 GR3 If literal-1 is a boolean zero-length literal
      *>     and the receiving operand is other than a dynamic-length
      *>     elementary item, literal-1 is treated as if it were
      *>     the figurative constant ZERO.
      *> Derivation (each receiver is sized exactly to its literal, so
      *> no padding/truncation rule is involved):
      *>  Q1 B"0101" GR1+GR3 value 0101      -> Q1=[0101]
      *>  A1 B'0110' same, apostrophe form    -> A1=[0110]
      *>  QX BX"A5" GR5/GR6 A=1010 5=0101     -> QX=[10100101]
      *>  AX BX'3C' 3=0011 C=1100             -> AX=[00111100]
      *>  VQ VALUE B'1'                       -> VQ=[1]
      *>  VX VALUE BX'F' F=1111               -> VX=[1111]
      *>  Z1..Z4: each field first set to B"1111", then MOVE of B"",
      *>  B'', BX"", BX'' - GR4/GR7 make each a zero-length boolean
      *>  literal, which §2023:14.9.25.4 GR3 treats as figurative ZERO,
      *>  so each receiver becomes all boolean zeros -> [0000]. An
      *>  implementation rejecting an empty spelling fails to compile;
      *>  one treating it as anything but a zero-length literal
      *>  would leave 1111 or differ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C02B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Q1 PIC 1(4).
       01 A1 PIC 1(4).
       01 QX PIC 1(8).
       01 AX PIC 1(8).
       01 VQ PIC 1    VALUE B'1'.
       01 VX PIC 1(4) VALUE BX'F'.
       01 Z1 PIC 1(4).
       01 Z2 PIC 1(4).
       01 Z3 PIC 1(4).
       01 Z4 PIC 1(4).
       PROCEDURE DIVISION.
       MAIN.
           MOVE B"0101" TO Q1
           MOVE B'0110' TO A1
           MOVE BX"A5" TO QX
           MOVE BX'3C' TO AX
           DISPLAY "Q1=[" Q1 "]"
           DISPLAY "A1=[" A1 "]"
           DISPLAY "QX=[" QX "]"
           DISPLAY "AX=[" AX "]"
           DISPLAY "VQ=[" VQ "]"
           DISPLAY "VX=[" VX "]"
           MOVE B"1111" TO Z1 Z2 Z3 Z4
           MOVE B"" TO Z1
           MOVE B'' TO Z2
           MOVE BX"" TO Z3
           MOVE BX'' TO Z4
           DISPLAY "Z1=[" Z1 "]"
           DISPLAY "Z2=[" Z2 "]"
           DISPLAY "Z3=[" Z3 "]"
           DISPLAY "Z4=[" Z4 "]"
           GOBACK.
       END PROGRAM L1C02B.
      *>--- test
      *> id: w73a-boolean-literal-non-boolean-character
      *> rules: [SR-8.3.3.4.3-2]
      *> portable: unverified
      *>---
      *> kb/Work PB1394 - ISO 8.3.3.4.3 SR2: "Boolean-character-1 shall
      *>  be a boolean character, '0' or '1'". B"012" is a boolean
      *>  literal holding the character 2; beside the item B it used to
      *>  compile as B followed by "012" and print QQQ012. COBOL2630.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGW73ABL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B PIC X(3) VALUE "QQQ".
       PROCEDURE DIVISION.
           DISPLAY B"012".
           STOP RUN.
      *>--- test
      *> id: w73a-hex-boolean-literal-non-hex-digit
      *> rules: [SR-8.3.3.4.3-3]
      *> portable: unverified
      *>---
      *> kb/Work PB1394 - ISO 8.3.3.4.3 SR3: "Hexadecimal-digit-1 shall
      *>  be a hexadecimal digit". BX"G1" is a hexadecimal-boolean
      *>  literal with a non-hexadecimal digit; beside the item BX it
      *>  used to compile as BX followed by "G1". COBOL2630.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGW73ABX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BX PIC X(3) VALUE "ZZZ".
       PROCEDURE DIVISION.
           DISPLAY BX"G1".
           STOP RUN.
      *>--- test
      *> id: w73a_prefix_literal_beside_named_item
      *> rules: [SR-8.3.3.4.3-3, SR-8.3.3.5.3-4, SR-8.3.5-5]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> kb/Work PB1441, PB1394 - a prefixed literal is one token
      *>  whatever its neighbour, and a data item named X, NX, B or BX
      *>  is an ordinary data-name beside it (8.3.5 rule 5: X" B" BX"
      *>  NX" are opening delimiters). Expected, derived: X then X"4142"
      *>  = ZZZAB (8.3.3.2.4 hexadecimal pairs); B then B"01" = QQQ01 (a
      *>  boolean literal DISPLAYs its boolean characters); BX"A" = 1010
      *>  (8.3.3.4.4 GR5, one hex digit is four boolean characters);
      *>  NX"0041" moved to a national item is the national character A
      *>  (8.3.3.5.4 GR4, four digits per character), displayed as A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W73APFX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(3) VALUE "ZZZ".
       01 B PIC X(3) VALUE "QQQ".
       01 BX PIC X(3) VALUE "BBB".
       01 NX PIC X(3) VALUE "NNN".
       01 BB PIC 1(4) USAGE BIT.
       01 NA PIC N(1).
       PROCEDURE DIVISION.
           DISPLAY X X"4142".
           DISPLAY B B"01".
           MOVE BX"A" TO BB.
           DISPLAY BX " " BB.
           MOVE NX"0041" TO NA.
           DISPLAY NX " " NA.
           GOBACK.
       END PROGRAM W73APFX.
