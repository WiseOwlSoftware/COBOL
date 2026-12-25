*>--- conformance-case
*> id: single_operand_argument_is_no_expression
*> rules: [2002-GR-14.8.4.3-8, 2014-GR-14.9.4.3-8, GR-14.9.4.4-8, 2002-GR-14.8.22.3-4,
*>    2014-GR-14.9.22.3-4, GR-14.9.23.4-4]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:14.9.4.4 GR8 and §2023:14.9.23.4 GR4 (the same at 2002 and 2014): "An argument that consists merely of a single
*> identifier or literal is regarded as an identifier or literal rather than an arithmetic or boolean expression."
*> Each statement passes the numeric item N, the boolean item B, "XY" and 1234, with no keyword.
*> N and B are identifiers, so they are passed by reference and the activated element changes them: N is 9 and B is 0011
*> afterwards; an expression is passed by content and leaves 7 and 1010.
*> 1234 is a literal, and its formal parameter is alphanumeric: "the conformance rules are the same as for a MOVE
*> statement" (§2023:14.8.2.3.3), which takes an integer literal. An arithmetic expression is no sending operand of a
*> MOVE, so a compiler that makes one of 1234 refuses the statement.
IDENTIFICATION DIVISION.
CLASS-ID. ARGONEC.
IDENTIFICATION DIVISION.
FACTORY.
PROCEDURE DIVISION.
METHOD-ID. TAKE4.
DATA DIVISION.
LINKAGE SECTION.
01 PN PIC 9(4).
01 PB PIC 1(4).
01 PX PIC X(2).
01 PL PIC X(4).
PROCEDURE DIVISION USING PN PB PX PL.
M1.
    DISPLAY "METHOD " PX " " PL
    MOVE 9 TO PN
    MOVE B"0011" TO PB.
END METHOD TAKE4.
END FACTORY.
END CLASS ARGONEC.
IDENTIFICATION DIVISION.
PROGRAM-ID. ARGONE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS ARGONEC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N PIC 9(4).
01 B PIC 1(4).
01 N-E PIC X(4).
01 B-E PIC X(4).
PROCEDURE DIVISION.
MAIN-P.
    MOVE 7 TO N
    MOVE B"1010" TO B
    CALL "ARGONES" AS NESTED USING N B "XY" 1234
    PERFORM SHOW-P
    MOVE 7 TO N
    MOVE B"1010" TO B
    INVOKE ARGONEC "TAKE4" USING N B "XY" 1234
    PERFORM SHOW-P
    STOP RUN.
SHOW-P.
    MOVE N TO N-E
    MOVE B TO B-E
    DISPLAY N-E " " B-E.
IDENTIFICATION DIVISION.
PROGRAM-ID. ARGONES.
DATA DIVISION.
LINKAGE SECTION.
01 PN PIC 9(4).
01 PB PIC 1(4).
01 PX PIC X(2).
01 PL PIC X(4).
PROCEDURE DIVISION USING PN PB PX PL.
M1.
    DISPLAY "PROGRAM " PX " " PL
    MOVE 9 TO PN
    MOVE B"0011" TO PB
    EXIT PROGRAM.
END PROGRAM ARGONES.
END PROGRAM ARGONE.
