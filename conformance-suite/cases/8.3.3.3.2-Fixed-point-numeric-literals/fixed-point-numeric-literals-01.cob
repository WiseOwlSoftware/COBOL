      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5529-value-over-31-digits
      *> rules: [GR-8.3.3.3.2-4]
      *> portable: unverified
      *>---
      *> kb/Work PB5529. 8.3.3.3.2: "The implementor shall allow for
      *> fixed-point numeric literals of 1 through 31 digits in length";
      *> this compiler's limit is 31, so the 32-digit VALUE literal below
      *> is refused at every edition (COBOL0801), as a 32-digit literal
      *> in a MOVE already was.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5529B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  B PIC 9(31) VALUE 12345678901234567890123456789012.
       PROCEDURE DIVISION.
           DISPLAY B
           STOP RUN.
      *>--- test
      *> id: pb5529_literal_capacity_value_clause
      *> rules: [GR-8.3.3.3.2-4]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5529. 8.3.3.3.2: "The implementor shall allow for
      *> fixed-point numeric literals of 1 through 31 digits in length"
      *> (cite.py --check OK). A VALUE-clause literal is a numeric
      *> literal like any other, so 19 digits (beyond COBOL-85's 18) and
      *> 31 digits are legal from COBOL-2002. The twins refused: a
      *> 19-digit literal at COBOL-85 (pb5529-value-of-19-digit-literal,
      *> COBOL0802) and a 32-digit literal at every edition
      *> (pb5529-value-over-31-digits, COBOL0801).
      *> EXPECTED OUTPUT, DERIVED: each item is an unsigned integer
      *> described with as many 9s as its literal has digits, so
      *> DISPLAY writes the literal's digits unchanged: 19, then 31.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5529A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9(19) VALUE 1234567890123456789.
       01  B PIC 9(31) VALUE 1234567890123456789012345678901.
       PROCEDURE DIVISION.
           DISPLAY A
           DISPLAY B
           GOBACK.
       END PROGRAM PB5529A.
      *>--- test
      *> id: l1c19-numeric-literal-without-digit
      *> rules: [SR-8.3.3.3.2-1]
      *> portable: unverified
      *>---
      *> ISO §2023:8.3.3.3.2 SR1 — a numeric literal shall contain at least
      *>   one digit
      *> "A literal shall contain at least one digit."
      *> OK  §2023:8.3.3.3.2 SR1  (Fixed-point numeric literals)
      *> ADD +1 TO N is valid (sign, then one digit). ADD + TO N writes
      *>   a
      *> would-be signed literal with no digit, so the source shall be
      *>   rejected
      *> in every edition. This is a pure formation rule: a digitless
      *>   string is
      *> no literal at all, so the rejection is a syntax (parse)
      *>   diagnostic.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C19K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC S9(4) VALUE 1.
       PROCEDURE DIVISION.
           ADD +1 TO N
           ADD + TO N
           STOP RUN.
      *>--- test
      *> id: pb1445_signed_literal_forms
      *> rules: [SR-8.3.3.3.2-2, 1985-SR-IV.4.2.2.2.2-2]
      *> accept: [85]
      *>---
      *> A SIGN ABUTTING ITS DIGITS IS PART OF THE LITERAL; A SEPARATED SIGN IN AN
      *> EXPRESSION IS A UNARY OPERATOR (kb/Work PB1445).
      *> ISO/IEC 1989:2023 §2023:8.3.3.3.2 SR2: "A literal shall not contain more than one sign
      *> character. If a sign is used, it shall appear as the leftmost character of the
      *> literal." So VALUE -5 / VALUE +4 and MOVE -3 / ADD -2 carry one-sign literals and
      *> must stay legal after the separated-sign screen (COBOL2155) was widened to every
      *> literal slot; `- 5` inside an arithmetic expression (a relation operand, COMPUTE)
      *> is the unary minus of §2023:8.8.1 applied to 5 and must also stay legal.
      *> Expected, by the rules: B = -5, C = +4; MOVE -3 TO A gives -3.00; ADD -2 gives
      *> -5.00; A = - 5 is TRUE (EQ); COMPUTE A = - 5 * 2 gives -10.00.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1445SL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC S9(5)V99.
       01 B PIC S9 VALUE -5.
       01 C PIC S9 VALUE +4.
       01 E PIC -(5)9.99.
       01 F PIC -9.
       PROCEDURE DIVISION.
       PB4305-LEAD.
           MOVE B TO F
           DISPLAY F
           MOVE C TO F
           DISPLAY F
           MOVE -3 TO A
           MOVE A TO E
           DISPLAY E
           ADD -2 TO A
           MOVE A TO E
           DISPLAY E
           IF A = - 5
               DISPLAY "EQ"
           ELSE
               DISPLAY "NE"
           END-IF
           COMPUTE A = - 5 * 2
           MOVE A TO E
           DISPLAY E
           EXIT PROGRAM.
       END PROGRAM PB1445SL.
      *>--- test
      *> id: pb1445_signed_literal_leftmost_sign
      *> rules: [SR-8.3.3.3.2-2, 1985-SR-IV.4.2.2.2.2-2]
      *> accept: [85]
      *>---
      *> ISO 8.3.3.3.2 2): "A literal shall not contain more than one sign character. If a sign is
      *> used, it shall appear as the leftmost character of the literal." A literal is ONE
      *> character-string and a space is a separator (8.3.5 1)), so a sign separated from its digits,
      *> or a second sign, is not part of any literal (kb/Work PB1445).
      *> POSITIVE half: a sign ABUTTING its digits is the literal's leftmost character, in a VALUE
      *> clause (literal-1, 13.18.63.2), an 88 VALUE, and a statement literal slot (MOVE / ADD). A
      *> relation operand and a COMPUTE expression are ARITHMETIC EXPRESSIONS, where a separated sign is
      *> the unary operator (8.8.1.2 Table 3), so `IF X = - 3` and `- 5 * - 2` stay legal.
      *> Expected (derived): A = -5 -> -005; B = +7 -> 007 (the - editing symbol prints a space for a
      *> positive value); X = -5 + 2 = -3 -> -003 and the relation is true -> EQ; Y = (-5) * (-2) = 10
      *> -> 010; C = -3 satisfies C-NEG -> C-NEG. Each leg fails if the sign is dropped or doubled.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1445POS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC S9(3) VALUE -5.
       01 B PIC S9(3) VALUE +7.
       01 C PIC S9 VALUE -3.
          88 C-NEG VALUE -3.
       01 X PIC S9(3).
       01 Y PIC S9(3).
       01 E PIC -999.
       PROCEDURE DIVISION.
       MAIN.
           MOVE A TO E
           DISPLAY E
           MOVE B TO E
           DISPLAY E
           MOVE -5 TO X
           ADD +2 TO X
           MOVE X TO E
           DISPLAY E
           IF X = - 3
               DISPLAY "EQ"
           END-IF
           COMPUTE Y = - 5 * - 2
           MOVE Y TO E
           DISPLAY E
           IF C-NEG
               DISPLAY "C-NEG"
           END-IF
           EXIT PROGRAM.
       END PROGRAM PB1445POS.
      *>--- test
      *> id: pb1446_comma_point_literal_value_and_size
      *> rules: [SR-8.3.3.3.2-3, GR-8.3.3.3.2-4, 1985-GR-IV.4.2.2.2.2-4]
      *> accept: [85]
      *>---
      *> kb/Work PB1446 - ISO 8.3.3.3.2 3) and 4) under DECIMAL-POINT IS COMMA, at the
      *>   rule's introducing edition (unchanged since COBOL-85).
      *> 3) "may appear anywhere within the literal except as the rightmost character":
      *>    the leftmost-comma literals -,5 and ,5 are 0.5 in magnitude.
      *> 4) "The value of a fixed-point numeric literal is the algebraic quantity
      *>    represented by the characters in the fixed-point numeric literal":
      *>    -,5 = -0.50 (0005}), +000123,4500 = 123.45 (1234E),
      *>    1,25 * -2 = -2.50 (0025}), 10 - -1,5 = 11.50 (0115{).
      *>    "The size ... is equal to the number of digits in the string of characters
      *>    in the literal": -000000000000000012 has 18 digits, inside COBOL-85's 18.
      *> 8.3.5 1) "The COBOL character space is a separator": in the condition-name
      *>    VALUE `1 ,5` the space ends the literal 1, so the list is {1, 0.5} and
      *>    1,5 (one literal, 1.5) is not in it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1446V.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DECIMAL-POINT IS COMMA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R1 PIC S9(3)V99 VALUE -,5.
       01  R2 PIC S9(3)V99 VALUE +000123,4500.
       01  R3 PIC S9(3)V99 VALUE ZERO.
       01  R4 PIC 9V9 VALUE ZERO.
           88 HALF-OR-ONE VALUE 1 ,5.
       01  R5 PIC S9(18) VALUE -000000000000000012.
       01  R5-E PIC +999999999999999999.
       01  R1-E PIC +999,99.
       01  R2-E PIC +999,99.
       01  R3-E PIC +999,99.
       PROCEDURE DIVISION.
       PB4305-LEAD.
           MOVE R1 TO R1-E
           DISPLAY R1-E
           MOVE R2 TO R2-E
           DISPLAY R2-E
           COMPUTE R3 = 1,25 * -2
           MOVE R3 TO R3-E
           DISPLAY R3-E
           COMPUTE R3 = 10 - -1,5
           MOVE R3 TO R3-E
           DISPLAY R3-E
           MOVE ,5 TO R4
           IF HALF-OR-ONE DISPLAY "0,5 IN LIST" END-IF
           MOVE 1 TO R4
           IF HALF-OR-ONE DISPLAY "1 IN LIST" END-IF
           MOVE 1,5 TO R4
           IF NOT HALF-OR-ONE DISPLAY "1,5 NOT IN LIST" END-IF
           MOVE R5 TO R5-E
           DISPLAY R5-E
           EXIT PROGRAM.
       END PROGRAM PB1446V.
