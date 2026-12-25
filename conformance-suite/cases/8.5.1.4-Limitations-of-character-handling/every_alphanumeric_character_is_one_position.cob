*>--- conformance-case
*> id: every_alphanumeric_character_is_one_position
*> rules: [GR-8.5.1.4-p1, 2014-GR-8.5.1.3-p1, 2002-GR-8.5.1.3-p1]
*> accept: {from: 2002}
*> requires: [A.3-46]
*> source-format: free
*>---
*> §2023:8.5.1.4 p1 (§2014:8.5.1.3 p1, §2002:8.5.1.3 p1): "Each coded character of the character sets supported by an
*> implementation is processed at runtime as a single character position." This is the test of the alphanumeric set;
*> every_national_character_is_one_position is that of the national set.
*> The program writes no character of the implementor's: it takes the first 300 positions of the national collating
*> sequence, or all if there are fewer, with CHAR-NATIONAL, and has DISPLAY-OF give the alphanumeric character of each, or a
*> question mark where there is none. In ISO/IEC 10646 the letters with accents of Latin-1 are among them. What DISPLAY-OF
*> gives for one character is one position long and is whole in an item of one position. Every two of them are joined in an
*> item of two positions, and each has to stay one position: in reference modification, in INSPECT TALLYING FOR CHARACTERS,
*> in a MOVE that truncates to one position and in REVERSE. An implementation that stores a character in one or two bytes and
*> counts the bytes does not print the line.
*> ALPHCHAR sets its first argument to 0 where the position is past the last one: EC-ARGUMENT-FUNCTION exists then
*> (§2023:15.16.3, §2023:15.3).
>>TURN EC-ARGUMENT-FUNCTION CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. ALPHPOS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 P PIC X(2).
01 R PIC X(2).
01 ONE-POS PIC X.
01 NAT PIC N USAGE NATIONAL.
01 CHARS.
   05 C PIC X OCCURS 300 TIMES.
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
        CALL "ALPHCHAR" USING PLACE NAT
        IF PLACE = 0 EXIT PERFORM END-IF
        ADD 1 TO CNT
        MOVE FUNCTION DISPLAY-OF (NAT "?") TO C (CNT)
        IF FUNCTION LENGTH (FUNCTION DISPLAY-OF (NAT "?")) NOT = 1 ADD 1 TO BAD END-IF
        IF C (CNT) NOT = FUNCTION DISPLAY-OF (NAT "?") ADD 1 TO BAD END-IF
        ADD 1 TO N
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
END PROGRAM ALPHPOS.
IDENTIFICATION DIVISION.
PROGRAM-ID. ALPHCHAR.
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
END PROGRAM ALPHCHAR.
