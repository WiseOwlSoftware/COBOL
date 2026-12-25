*>--- conformance-case
*> id: suite23_symbolic_characters_clause
*> rules: [GR-12.3.7.4-11, FMT-12.3.7.2, 2002-GR-12.2.6.3-11,
*>    2014-GR-12.3.6.3-11]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:12.3.7.4 GR11: "When the SYMBOLIC CHARACTERS clause is specified: a) Symbolic-character-1 defines a figurative constant. b)
*> When ALPHANUMERIC is specified or implied, the value of figurative constant symbolic-character-1 is the representation
*> of the coded character at ordinal position integer-1 in the native alphanumeric character set or, if the IN phrase is
*> specified, in the character set referenced by alphabet-name-3. c) When NATIONAL is specified, the value of
*> figurative constant symbolic-character-1 is the internal representation of the character at ordinal position integer-1 in
*> the native national character set or, if the IN phrase is specified, in the character set referenced by
*> alphabet-name-3."
*> a: SYM-A fills an item of three characters, as a VALUE and as the operand of a MOVE, and is one character in a
*> STRING statement (§2023:8.3.3.6.4). b: STANDARD-1 has A at the ordinal position 66 and B at 67; the alphabet
*> OWN has Q first and P second. FIVE and FIVE-N are the fifth character of the native set, once without the IN phrase and once
*> IN an alphabet that is the native set, so they are equal; which character it is, is the implementor's. c: UCS-4 has A at
*> the ordinal position 66 as well.
*> Fails if a symbolic character is not repeated, if the IN phrase is not followed, if the position is counted from zero, or
*> if the national value is another one.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23SYMC.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    ALPHABET STD IS STANDARD-1
    ALPHABET OWN IS "Q" "P"
    ALPHABET NAT IS NATIVE
    ALPHABET UC FOR NATIONAL IS UCS-4
    SYMBOLIC CHARACTERS SYM-A SYM-B ARE 66 67 IN STD
    SYMBOLIC CHARACTERS FOR ALPHANUMERIC SYM-P SYM-Q ARE 2 1 IN OWN
    SYMBOLIC CHARACTERS FIVE IS 5
    SYMBOLIC CHARACTERS FIVE-N IS 5 IN NAT
    SYMBOLIC CHARACTERS FOR NATIONAL SYM-NA IS 66 IN UC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 V PIC X(3) VALUE SYM-A.
01 M PIC X(3) VALUE SPACES.
01 T PIC X(5) VALUE SPACES.
01 F PIC X(2) VALUE FIVE.
01 N PIC N(2) VALUE N"--".
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "VALUE  " V
    MOVE SYM-B TO M
    DISPLAY "MOVE   " M
    STRING SYM-A "-" SYM-Q "-" SYM-P DELIMITED BY SIZE INTO T
    DISPLAY "STRING " T
    IF F = FIVE-N AND F NOT = SYM-A
        DISPLAY "NATIVE SET, THE SAME CHARACTER"
    ELSE
        DISPLAY "NATIVE SET, ANOTHER CHARACTER"
    END-IF
    MOVE SYM-NA TO N
    IF N = N"AA"
        DISPLAY "NATIONAL AA"
    ELSE
        DISPLAY "ANOTHER NATIONAL VALUE"
    END-IF
    STOP RUN.
