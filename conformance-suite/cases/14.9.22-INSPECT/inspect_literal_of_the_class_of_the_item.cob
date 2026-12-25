*>--- conformance-case
*> id: inspect_literal_of_the_class_of_the_item
*> rules: [2002-SR-14.8.21.2-3, 2014-SR-14.9.21.2-3, SR-14.9.22.3-3]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:14.9.22.3 SR3: "Each literal shall be an alphanumeric, boolean, or national literal", and
*> ZERO is the figurative constant for a boolean item. A1A1 has two 1s, 0100 has three zeros, AAXAA
*> has four As. "If literal-1, literal-2, or literal-4 is a figurative constant, it refers to an implicit one character
*> data item": two characters stand before the one space of AB C, and CONVERTING SPACE replaces that one. Control of pb1029-inspect-numeric-literal,
*> pb1127-inspect-boolean-figurative-not-zero and pb1127-inspect-zero-length-literal.
IDENTIFICATION DIVISION.
PROGRAM-ID. INSPLIT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 WS-A PIC X(10) VALUE "A1A1".
01 B    PIC 1(4)  VALUE B"0100".
01 X    PIC X(5)  VALUE "AAXAA".
01 N    PIC 9     VALUE 0.
01 E    PIC X.
01 Y    PIC X(4)  VALUE "AB C".
PROCEDURE DIVISION.
MAIN-P.
    INSPECT WS-A TALLYING N FOR ALL "1"
    MOVE N TO E
    DISPLAY E
    MOVE 0 TO N
    INSPECT B TALLYING N FOR ALL ZERO
    MOVE N TO E
    DISPLAY E
    MOVE 0 TO N
    INSPECT X TALLYING N FOR ALL "A"
    MOVE N TO E
    DISPLAY E
    MOVE 0 TO N
    INSPECT Y TALLYING N FOR CHARACTERS BEFORE INITIAL SPACE
    MOVE N TO E
    DISPLAY E
    INSPECT Y CONVERTING SPACE TO "*"
    DISPLAY Y
    STOP RUN.
