*>--- conformance-case
*> id: every_national_character_is_one_position
*> rules: [GR-8.5.1.4-2, GR-8.5.1.4-p1, 2014-GR-8.5.1.3-2, 2014-GR-8.5.1.3-p1, 2002-GR-8.5.1.3-2, 2002-GR-8.5.1.3-p1, GR-14.2.3-2, 2014-GR-14.2.3-2, 2002-GR-14.1.3-2]
*> accept: {from: 2002}
*> requires: [A.3-46]
*> source-format: free
*>---
*> §2014:8.5.1.3 p1: "Each coded character of the character sets supported by an implementation is processed at runtime as a
*> single character position." GR2: with ISO/IEC 10646, "The high-half 2 octets and the low-half 2 octets of a four-octet
*> sequence defined in the UTF-16 format of ISO/IEC 10646 are each treated as a single character position."
*> The program writes no character of the implementor's: it takes every 256th position of the national collating sequence, up
*> to 300 of them, with CHAR-NATIONAL. In a UTF-16 set in code order the high half D800 and the low half DC00 are among them.
*> It joins every two of them, C(I) and C(J), in an item of two positions, and each has to stay one position: in reference
*> modification, in INSPECT TALLYING FOR CHARACTERS, in a MOVE that truncates to one position and in REVERSE. That holds
*> for each character of every set (p1) and for each half (GR2), so every implementation prints the same line. One that takes
*> a high half and the low half after it for one character does not.
*> A set without halves passes and shows p1 only. NATCHAR sets its first argument to 0 where the position is past the last one:
*> EC-ARGUMENT-FUNCTION exists then (§2014:15.15.2 AR2, §2014:15.3).
>>TURN EC-ARGUMENT-FUNCTION CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. HALVES.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 P PIC N(2) USAGE NATIONAL.
01 R PIC N(2) USAGE NATIONAL.
01 ONE-POS PIC N USAGE NATIONAL.
01 CHARS.
   05 C PIC N USAGE NATIONAL OCCURS 300 TIMES.
01 N PIC 9(9) VALUE 1.
01 PLACE PIC 9(9) VALUE 1.
01 CNT PIC 9(4) VALUE 0.
01 I PIC 9(4).
01 J PIC 9(4).
01 T PIC 9(4).
01 BAD PIC 9(9) VALUE 0.
PROCEDURE DIVISION.
M1.
    PERFORM UNTIL CNT = 300
        MOVE N TO PLACE
        CALL "NATCHAR" USING PLACE ONE-POS
        IF PLACE = 0 EXIT PERFORM END-IF
        ADD 1 TO CNT
        MOVE ONE-POS TO C (CNT)
        ADD 256 TO N
    END-PERFORM
    PERFORM VARYING I FROM 1 BY 1 UNTIL I > CNT
        PERFORM VARYING J FROM 1 BY 1 UNTIL J > CNT
            PERFORM ONE-PAIR
        END-PERFORM
    END-PERFORM
    IF CNT > 0 AND BAD = 0 DISPLAY "EACH IS ONE POSITION" ELSE DISPLAY "NOT ONE POSITION" END-IF
    STOP RUN.
ONE-PAIR.
    STRING C (I) C (J) DELIMITED BY SIZE INTO P
    IF P (1:1) NOT = C (I) OR P (2:1) NOT = C (J) ADD 1 TO BAD END-IF
    MOVE 0 TO T
    INSPECT P TALLYING T FOR CHARACTERS
    IF T NOT = 2 ADD 1 TO BAD END-IF
    MOVE P TO ONE-POS
    IF ONE-POS NOT = C (I) ADD 1 TO BAD END-IF
    MOVE FUNCTION REVERSE (P) TO R
    IF R (1:1) NOT = C (J) OR R (2:1) NOT = C (I) ADD 1 TO BAD END-IF.
END PROGRAM HALVES.
IDENTIFICATION DIVISION.
PROGRAM-ID. NATCHAR.
DATA DIVISION.
LINKAGE SECTION.
01 R PIC 9(9).
01 C PIC N USAGE NATIONAL.
PROCEDURE DIVISION USING R C.
DECLARATIVES.
D1 SECTION.
    USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
D1-P.
    MOVE 0 TO R
    EXIT PROGRAM.
END DECLARATIVES.
MAIN-S SECTION.
M1.
    MOVE FUNCTION CHAR-NATIONAL (R) TO C
    EXIT PROGRAM.
END PROGRAM NATCHAR.
