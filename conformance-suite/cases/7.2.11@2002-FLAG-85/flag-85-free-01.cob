*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb5600-flag85-options-and-defaults
*> rules: [2002-FMT-7.2.11.1, 2002-SR-7.2.11.2-1, 2002-GR-7.2.11.3-1, 2002-GR-7.2.11.3-2, 2002-GR-7.2.11.3-3, 2002-GR-7.2.11.3-4, 2002-GR-7.2.11.3-5, 2002-GR-7.2.3-4]
*> accept: [2002]
*> portable: unverified
*>---
*> kb/Work PB5600. The FLAG-85 directive of §2002:7.2.11 is a real directive: its general format prints
*> `>> FLAG-85 { ALL | |option ...| } { ON | OFF }` with ALL and ON NOT underlined, so each is an optional word and the
*> default of its braces (§2002:5.1.5.2), and the options (CORRESPONDING, DE-EDITING, DIVIDE, FUNCTION-ARGUMENT, MOVE,
*> NUMVAL, SET, STANDARD-1, STANDARD-2, ZERO-LENGTH) are choice-indicator words of one brace, in any order, each once. It
*> may be written only between clauses outside the procedure division and between statements within it (§2002:7.2.11.2
*> SR1), and §2002:7.2.11.3 GR1 asks for a warning mechanism, which never changes what the program does: GR2 enables
*> it for the text that follows, GR3 disables it, GR5 makes OFF the default.
*>
*> Every spelling below is legal: an option list with ON omitted, ALL alone, ALL OFF, a lone OFF, a bare directive,
*> and a directive between two statements. Each is processed, none changes the program: NUMVAL is flagged (GR4 g)
*> and still returns its value, FUNCTION NUMVAL("123") = 123, which PIC 9(5) displays as 00123.
*>
*> EXPECTED OUTPUT, DERIVED FROM THE SPEC AND NOT FROM A RUN: "00123".
IDENTIFICATION DIVISION.
PROGRAM-ID. PB5600F85.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
>>FLAG-85 STANDARD-1 STANDARD-2 ON
    ALPHABET A1 IS STANDARD-1.
DATA DIVISION.
WORKING-STORAGE SECTION.
>>FLAG-85 ALL
01 Y PIC X(10) VALUE "123".
>>FLAG-85 ALL OFF
01 X PIC 9(5) VALUE 0.
PROCEDURE DIVISION.
MAIN-PARA.
>>FLAG-85 NUMVAL
    COMPUTE X = FUNCTION NUMVAL(Y)
>>FLAG-85 CORRESPONDING DE-EDITING DIVIDE FUNCTION-ARGUMENT MOVE SET ZERO-LENGTH OFF
>>FLAG-85 OFF
>>FLAG-85
    DISPLAY X
    GOBACK.
END PROGRAM PB5600F85.
*>--- test
*> id: pb5600-flag85-trailing-text
*> rules: [2002-FMT-7.2.11.1, 2002-SR-7.2.2-4]
*> portable: unverified
*>---
*> kb/Work PB5600. §2002:7.2.2 SR4: "When the reference format is free-form, a compiler directive may be followed only
*> by space characters and an optional inline comment", and §2002:7.2.11.1 prints the FLAG-85 format as an option list or
*> ALL, then ON or OFF. `>>FLAG-85 ALL ON JUNK` writes a word after the format is complete, so the directive is
*> malformed (COBOL1622); the compiler accepted it in silence before kb/Work PB5600.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB5600N1.
PROCEDURE DIVISION.
    DISPLAY "A"
>>FLAG-85 ALL ON JUNK
    DISPLAY "B"
    STOP RUN.
*>--- test
*> id: pb5745-corresponding-constant-subscript
*> rules: [2002-GR-7.2.11.3-1, 2002-GR-7.2.11.3-2, 2002-GR-7.2.11.3-4]
*> accept: [2002]
*> portable: unverified
*>---
*> kb/Work PB5745. §2002:7.2.11.3 GR4 b flags a CORRESPONDING statement "if subscripting with other than a constant is
*> specified on any of the operands". §2002:13.9.2 SR2 lets a constant-name stand "anywhere that a format specifies a
*> literal", so the subscript K, a constant entry, is a constant and the MOVE CORRESPONDING below is NOT flagged; it
*> moves A of occurrence 2 of E1 (7) to A of occurrence 1 of E2. A warning never changes the result.
*>
*> EXPECTED OUTPUT, DERIVED FROM THE SPEC AND NOT FROM A RUN: "7".
IDENTIFICATION DIVISION.
PROGRAM-ID. PB5745CS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 K CONSTANT AS 2.
01 G1.
   05 E1 OCCURS 3.
      10 A PIC 9 VALUE 7.
01 G2.
   05 E2 OCCURS 3.
      10 A PIC 9 VALUE 0.
PROCEDURE DIVISION.
MAIN-PARA.
>>FLAG-85 CORRESPONDING ON
    MOVE CORRESPONDING E1 (K) TO E2 (1)
    DISPLAY A OF E2 (1)
    GOBACK.
END PROGRAM PB5745CS.
