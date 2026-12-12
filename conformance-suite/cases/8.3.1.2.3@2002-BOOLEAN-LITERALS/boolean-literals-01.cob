      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2002-boolean-literal-zero-length
      *> rules: [2002-FMT-8.3.1.2.3.1, 2002-SR-8.3.1.2.3.2-1]
      *> portable: unverified
      *>---
      *> §2002:8.3.1.2.3.1 writes the content of every boolean literal
      *> in
      *> braces, one or more occurrences, and §2002:8.3.1.2.3.2 SR1
      *> requires
      *> its length to "be greater than zero": B"" is not a COBOL-2002
      *> boolean literal and the program is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2BOL02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
           01 B1 PIC 1(4).
       PROCEDURE DIVISION.
           MOVE B"" TO B1
           STOP RUN.
      *>--- test
      *> id: g2002-hex-boolean-literal-zero-length
      *> rules: [2002-FMT-8.3.1.2.3.1, 2002-SR-8.3.1.2.3.2-1]
      *> portable: unverified
      *>---
      *> §2002:8.3.1.2.3.1 writes the content of every boolean literal
      *> in
      *> braces, one or more occurrences, and §2002:8.3.1.2.3.2 SR1
      *> requires
      *> its length to "be greater than zero": BX'' is not a COBOL-2002
      *> boolean literal and the program is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2BOL03.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
           01 B1 PIC 1(4).
       PROCEDURE DIVISION.
           MOVE BX'' TO B1
           STOP RUN.
      *>--- test
      *> id: g2002_boolean_literal_forms
      *> rules: [2002-FMT-8.3.1.2.3.1, 2002-SR-8.3.1.2.3.2-1]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:8.3.1.2.3.1 - format 1 B"..." / B'...' and format 2
      *> BX"..." / BX'...', each with one or more characters, accepted.
      *> §2002:8.3.1.2.3.2 SR1 - "shall be greater than zero and less
      *> than or equal to 160 boolean character positions": B'1' (1) and
      *> the
      *> 40-digit BX literal (40 x 4 = 160 positions, §2002:8.3.1.2.3.3
      *> GR4)
      *> are accepted; the zero-length, 161-position (format 1) and
      *> 164-position (format 2) twins are refused.
      *> §2002:8.3.1.2.3.3 GR3 and GR5 give the values: B"1010" is 1010,
      *> B'1' is 1, BX"A5" is 10100101 and BX'0F' is 00001111; the
      *> 160-bit item holds 80 ones (20 x F), 76 zeros (19 x 0) and
      *> 4 ones (a final F), so position 1 is 1, positions 80-81 are 10
      *> and position 160 is 1. A boolean receiver is zero-filled on
      *> the right (§2002:14.5.8 GR6), so position 160 is 1 only if
      *> all 160 positions of the literal reach the item.
      *> EXPECTED, DERIVED: 1[1010][1] 2[10100101][00001111]
      *> 3[1][10][1].
      *> A wrong digit expansion or a truncated literal changes a line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2BOL01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
           01 B1 PIC 1(4) VALUE B"1010".
           01 B2 PIC 1(1) VALUE B'1'.
           01 B3 PIC 1(8) VALUE BX"A5".
           01 B4 PIC 1(8) VALUE BX'0F'.
           01 B160 PIC 1(160).
       PROCEDURE DIVISION.
           DISPLAY "1[" B1 "][" B2 "]"
           DISPLAY "2[" B3 "][" B4 "]"
           MOVE BX"FFFFFFFFFFFFFFFFFFFF0000000000000000000F"
               TO B160
           DISPLAY "3[" B160(1:1) "][" B160(80:2) "][" B160(160:1) "]"
           GOBACK.
       END PROGRAM G2BOL01.
      *>--- test
      *> id: g2002_boolean_literal_class
      *> rules: [2002-GR-8.3.1.2.3.3-2]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:8.3.1.2.3.3 GR2 - "Boolean literals are of the class
      *>   and category boolean." Each leg is a rule that gives a
      *>   class-boolean operand an answer an alphanumeric one would
      *>   not get:
      *> §2002:8.8.4.1.1.7 - operands of class boolean of unequal
      *>   length compare "as though the shorter operand were
      *>   extended on the right by sufficient boolean zeros". BB is
      *>   B"1010", so BB = B"101" and BB = B"10100" are TRUE (lines
      *>   R1, R2); as alphanumeric operands they would be padded with
      *>   spaces and compare unequal. BB = B"1011" is FALSE (R3, the
      *>   control that the comparison looks at values).
      *> §2002:15.39.3 RV1 - for a boolean literal LENGTH counts
      *>   boolean positions: B"101" is 3 (L1) and BX"F" is 4 (L2,
      *>   §2002:8.3.1.2.3.3 GR4/GR5: F is B"1111"); an alphanumeric
      *>   reading of BX"F" would count 1 position.
      *> A VALUE B"1010" on a PIC 1(4) USAGE BIT item and a MOVE of
      *>   BX"C" to it display as boolean digits (V1, M1: C is
      *>   B"1100").
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2BOOL01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  BB  PIC 1(4) USAGE BIT VALUE B"1010".
       01  BM  PIC 1(4) USAGE BIT VALUE B"0000".
       01  L   PIC 9(3).
       PROCEDURE DIVISION.
           IF BB = B"101"
               DISPLAY "R1 EQUAL"
           ELSE
               DISPLAY "R1 UNEQUAL"
           END-IF.
           IF BB = B"10100"
               DISPLAY "R2 EQUAL"
           ELSE
               DISPLAY "R2 UNEQUAL"
           END-IF.
           IF BB = B"1011"
               DISPLAY "R3 EQUAL"
           ELSE
               DISPLAY "R3 UNEQUAL"
           END-IF.
           MOVE FUNCTION LENGTH(B"101") TO L.
           DISPLAY "L1 " L.
           MOVE FUNCTION LENGTH(BX"F") TO L.
           DISPLAY "L2 " L.
           DISPLAY "V1 " BB.
           MOVE BX"C" TO BM.
           DISPLAY "M1 " BM.
           GOBACK.
       END PROGRAM G2BOOL01.
      *>--- test
      *> id: g2002-boolean-literal-161-positions
      *> rules: [2002-SR-8.3.1.2.3.2-1]
      *> portable: unverified
      *>---
      *> §2002:8.3.1.2.3.2 SR1 - the length "shall be greater than zero
      *> and less than or equal to 160 boolean character positions".
      *> The format-1 literal below holds 161 boolean characters, one
      *> past the 2002 bound, continued with the fixed continuation
      *> indicator (§2002:6.2.4), and is refused. Its 160-position
      *> accepted twin is g2002_boolean_literal_forms.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2BOL05.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
           01 B1 PIC 1(161).
       PROCEDURE DIVISION.
           MOVE B"111111111111111111111111111111111111111111111111111111
      -    "111111111111111111111111111111111111111111111111111111111111
      -    "11111111111111111111111111111111111111111111111"
               TO B1
           STOP RUN.
      *>--- test
      *> id: g2002-hex-boolean-literal-164-positions
      *> rules: [2002-SR-8.3.1.2.3.2-1]
      *> portable: unverified
      *>---
      *> §2002:8.3.1.2.3.2 SR1 - at most 160 boolean character
      *> positions.
      *> Each hexadecimal digit is four boolean characters
      *> (§2002:8.3.1.2.3.3 GR4), so the 41-digit BX literal below is
      *> 164
      *> positions and is refused. Its 40-digit (160) twin is
      *> g2002_boolean_literal_forms.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2BOL04.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
           01 B1 PIC 1(164).
       PROCEDURE DIVISION.
           MOVE BX"FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF"
               TO B1
           STOP RUN.
