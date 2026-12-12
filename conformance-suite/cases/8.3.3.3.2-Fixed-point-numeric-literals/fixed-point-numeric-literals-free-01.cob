*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1446-leading-zeros-count-toward-literal-size
*> rules: [GR-8.3.3.3.2-4]
*> portable: unverified
*>---
      *> kb/Work PB1446 - ISO 8.3.3.3.2 4) "The size of a fixed-point numeric literal is
      *>   equal to the number of digits in the string of characters in the literal":
      *>   leading zeros are digits, so -0000000000000000001 (value -1) has size 19 and
      *>   exceeds COBOL-85's 18-digit literal ceiling (COBOL0802); 2002 and later
      *>   admit 1 through 31 digits.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1446S.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R1 PIC S9(18) VALUE ZERO.
       PROCEDURE DIVISION.
           MOVE -0000000000000000001 TO R1
           DISPLAY R1
           STOP RUN.
*>--- test
*> id: pb1445-add-decimal-sign-separated
*> rules: [SR-8.3.3.3.2-2]
*> portable: unverified
*>---
      *> ISO 8.3.3.3.2 2): "A literal shall not contain more than one sign character. If a sign is
      *> used, it shall appear as the leftmost character of the literal." A literal is ONE
      *> character-string and a space is a separator (8.3.5 1)), so a sign separated from its digits,
      *> or a second sign, is not part of any literal (kb/Work PB1445).
      *> NEGATIVE: an ADD literal whose sign is separated (`ADD - .5`).
      *> Not a literal, so refused COBOL2155 at every edition (the rule has no introducing edition).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1445N7.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B PIC S9V9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN.
           ADD - .5 TO B
           STOP RUN.
*>--- test
*> id: pb1445-condition-value-separated-sign
*> rules: [SR-8.3.3.3.2-2]
*> portable: unverified
*>---
      *> A SIGN SEPARATED FROM ITS DIGITS IN A LEVEL-88 VALUE (kb/Work PB1445).
      *> ISO/IEC 1989:2023 §2023:8.3.3.3.2 SR2: "If a sign is used, it shall appear as the
      *> leftmost character of the literal", and a space is a separator (§2023:8.3.5 SR1), so
      *> `- 5` is a sign and then the literal 5 — not the literal -5 — and a VALUE
      *> position admits no expression. It used to be taken silently as -5 (C1 true for
      *> B = -5); now COBOL2155.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1445CV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B PIC S9.
          88 C1 VALUE - 5.
       PROCEDURE DIVISION.
           DISPLAY "RAN"
           STOP RUN.
*>--- test
*> id: pb1445-display-sign-separated
*> rules: [SR-8.3.3.3.2-2]
*> portable: unverified
*>---
      *> ISO 8.3.3.3.2 2): "A literal shall not contain more than one sign character. If a sign is
      *> used, it shall appear as the leftmost character of the literal." A literal is ONE
      *> character-string and a space is a separator (8.3.5 1)), so a sign separated from its digits,
      *> or a second sign, is not part of any literal (kb/Work PB1445).
      *> NEGATIVE: a DISPLAY literal whose sign is separated (`DISPLAY - 5`).
      *> Not a literal, so refused COBOL2155 at every edition (the rule has no introducing edition).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1445N6.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B PIC S9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY - 5
           STOP RUN.
*>--- test
*> id: pb1445-move-separated-sign
*> rules: [SR-8.3.3.3.2-2]
*> portable: unverified
*>---
      *> A SIGN SEPARATED FROM ITS DIGITS IN A PROCEDURE LITERAL SLOT (kb/Work PB1445).
      *> MOVE's sending operand is identifier-1 or literal-1 (ISO/IEC 1989:2023 §2023:14.9.25.2),
      *> never an arithmetic expression, and §2023:8.3.3.3.2 SR2 puts a sign INSIDE a literal only
      *> as its leftmost character — `- .5` separated by a space is not the literal -.5.
      *> The grammar's `signedNumericLiteral : (PLUS | MINUS)? numericLiteralCore` read it
      *> as -0.50 through GetText(); LiteralScreen now refuses it, COBOL2155.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1445MV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC S9(5)V99.
       PROCEDURE DIVISION.
           MOVE - .5 TO A
           DISPLAY A
           STOP RUN.
*>--- test
*> id: pb1445-value-double-sign
*> rules: [SR-8.3.3.3.2-2]
*> portable: unverified
*>---
      *> TWO SIGN CHARACTERS ON A VALUE LITERAL (kb/Work PB1445).
      *> ISO/IEC 1989:2023 §2023:8.3.3.3.2 SR2: "A literal shall not contain more than one sign
      *> character." Every VALUE format writes literal-n (§2023:13.18.63.2) and admits no
      *> arithmetic expression, so `--5` is no literal. Until PB1445 the VALUE reader
      *> stripped any number of signs and this reached the C# backend as a decrement
      *> operator (CS1059, exit 70); now COBOL2155 names the rule.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1445DS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B PIC S9 VALUE --5.
       PROCEDURE DIVISION.
           DISPLAY B
           STOP RUN.
*>--- test
*> id: pb1445-value-mixed-signs
*> rules: [SR-8.3.3.3.2-2]
*> portable: unverified
*>---
      *> ISO 8.3.3.3.2 2): "A literal shall not contain more than one sign character. If a sign is
      *> used, it shall appear as the leftmost character of the literal." A literal is ONE
      *> character-string and a space is a separator (8.3.5 1)), so a sign separated from its digits,
      *> or a second sign, is not part of any literal (kb/Work PB1445).
      *> NEGATIVE: a VALUE literal with two DIFFERENT signs (`+-5`).
      *> Not a literal, so refused COBOL2155 at every edition (the rule has no introducing edition).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1445N2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B PIC S9 VALUE +-5.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
*>--- test
*> id: pb1445-value-sign-separated
*> rules: [SR-8.3.3.3.2-2]
*> portable: unverified
*>---
      *> ISO 8.3.3.3.2 2): "A literal shall not contain more than one sign character. If a sign is
      *> used, it shall appear as the leftmost character of the literal." A literal is ONE
      *> character-string and a space is a separator (8.3.5 1)), so a sign separated from its digits,
      *> or a second sign, is not part of any literal (kb/Work PB1445).
      *> NEGATIVE: a VALUE literal whose sign is separated by a space (`- 5`).
      *> Not a literal, so refused COBOL2155 at every edition (the rule has no introducing edition).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1445N3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B PIC S9 VALUE - 5.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
*>--- test
*> id: pb1446-comma-literal-after-space-is-not-fused
*> rules: [SR-8.3.3.3.2-3]
*> portable: unverified
*>---
      *> kb/Work PB1446 - ISO 8.3.5: a space before the comma begins a NEW character-string,
      *>   so `1 ,5` is the integer 1 followed by the literal ,5 - two operands with no
      *>   operator - and it was fused into the interior-point literal 1,5 (= 1.5).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1446N.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DECIMAL-POINT IS COMMA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R1 PIC 9V9 VALUE ZERO.
       01  R2 PIC 9V9 VALUE ZERO.
       01  R3 PIC 9V9 VALUE ZERO.
       PROCEDURE DIVISION.
           MOVE 1,5 TO R1
           MOVE ,5 TO R2
           COMPUTE R3 = 1 ,5
           DISPLAY R1 " " R2 " " R3
           STOP RUN.
*>--- test
*> id: pb1446_comma_decimal_leftmost_literal_stands_alone
*> rules: [SR-8.3.3.3.2-3, GR-8.3.3.3.2-4]
*> accept: [2023]
*> portable: unverified
*>---
      *> PB1446 - ISO 8.3.3.3.2 / 8.3.5: under DECIMAL-POINT IS COMMA a leftmost-comma
      *>   literal is its own character-string: `,5` is 0.5 and `1 + ,5` is 1.5.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1446P.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DECIMAL-POINT IS COMMA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R1 PIC 9V9 VALUE ZERO.
       01  R2 PIC 9V9 VALUE ZERO.
       01  R3 PIC 9V9 VALUE ZERO.
       PROCEDURE DIVISION.
           MOVE 1,5 TO R1
           MOVE ,5 TO R2
           COMPUTE R3 = 1 + ,5
           DISPLAY R1 " " R2 " " R3
           GOBACK.
END PROGRAM PB1446P.
