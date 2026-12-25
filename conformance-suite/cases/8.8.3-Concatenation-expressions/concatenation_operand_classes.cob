*>--- conformance-case
*> id: concatenation_operand_classes
*> rules: [FMT-8.8.3.1, SR-8.8.3.2-1, GR-8.8.3.3-1, GR-8.8.3.3-2, GR-8.8.3.3-3, 2014-FMT-8.8.3.1, 2014-SR-8.8.3.2-1,
*>    2014-GR-8.8.3.3-1, 2014-GR-8.8.3.3-2, 2014-GR-8.8.3.3-3, 2002-FMT-8.8.3.1, 2002-SR-8.8.3.2-1, 2002-GR-8.8.3.3-1,
*>    2002-GR-8.8.3.3-2, 2002-GR-8.8.3.3-3]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2014:8.8.3.2 SR1: "Both operands shall be of the same class, either alphanumeric, boolean, or national, except that a
*> figurative constant may be specified as one or both operands." §2014:8.8.3.3 GR2: "The value of a concatenation expression
*> shall be the concatenation of the value of the literals, figurative constants, and concatenation expressions of which it
*> is composed." §2014:8.8.3.3 GR1: with one figurative constant the class is the other operand's; with two it is
*> alphanumeric.
*> Two literals of each class; a figurative constant first, last and between; two figurative constants; a chain, whose first
*> operand is a concatenation expression. A figurative constant that is an operand is one character long
*> (§2014:8.3.1.2.5 GR3a). A leading figurative constant takes the class of the second operand: QUOTE & N"AB" is national
*> and ZERO & B"10" is boolean, not alphanumeric, so SR1 lets a third operand of that class follow. A national or boolean value is compared inside the program: its display form is the
*> implementor's. Each comparison names the value the rule gives and a compiler with another value prints OTHER.
IDENTIFICATION DIVISION.
PROGRAM-ID. CATCLASS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC X(5) VALUE "AB" & "CDE".
01 N PIC N(4) USAGE NATIONAL VALUE N"AB" & N"CD".
01 B PIC 1(4) VALUE B"01" & B"10".
01 L PIC 9(2).
01 LE PIC Z9.
PROCEDURE DIVISION.
M1.
    DISPLAY A
    IF N = N"ABCD"
        DISPLAY "NATIONAL ABCD"
    ELSE
        DISPLAY "NATIONAL OTHER"
    END-IF
    IF B = B"0110"
        DISPLAY "BOOLEAN 0110"
    ELSE
        DISPLAY "BOOLEAN OTHER"
    END-IF
    MOVE "A" & "B" & "C" & "D" & "E" TO A
    DISPLAY A
    MOVE SPACE & "B" & ZERO & QUOTE & "E" TO A
    DISPLAY A
    MOVE ZERO & SPACE & ZERO TO A
    DISPLAY A "."
    MOVE N"A" & ZERO & SPACE & N"D" TO N
    IF N = N"A0 D"
        DISPLAY "NATIONAL A0 D"
    ELSE
        DISPLAY "NATIONAL OTHER"
    END-IF
    MOVE B"1" & ZERO & B"11" TO B
    IF B = B"1011"
        DISPLAY "BOOLEAN 1011"
    ELSE
        DISPLAY "BOOLEAN OTHER"
    END-IF
    MOVE QUOTE & N"AB" & N"C" TO N
    IF N = N"""ABC"
        DISPLAY "NATIONAL QUOTE FIRST"
    ELSE
        DISPLAY "NATIONAL OTHER"
    END-IF
    MOVE ZERO & B"10" & B"1" TO B
    IF B = B"0101"
        DISPLAY "BOOLEAN ZERO FIRST"
    ELSE
        DISPLAY "BOOLEAN OTHER"
    END-IF
    MOVE FUNCTION LENGTH ("AB" & SPACE & "CDE") TO L
    MOVE L TO LE
    DISPLAY "LENGTH" LE
    STOP RUN.
