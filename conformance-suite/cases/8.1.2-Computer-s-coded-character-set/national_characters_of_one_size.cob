*>--- conformance-case
*> id: national_characters_of_one_size
*> rules: [GR-8.1.2-2, 2014-GR-8.1.1-2, 2002-GR-8.1.1-2]
*> accept: {from: 2002}
*> requires: [A.3-46, A.4.12]
*> source-format: free
*>---
*> §2023:8.1.2 GR2, §2014:8.1.1 GR2, §2002:8.1.1 GR2: "The number of bytes used in the memory of the computer to represent characters
*> in the national coded character set shall be the same for all characters in that coded character set; the number of bytes shall
*> be determined at compile time."
*> How many bytes, and which characters the set has, is the implementor's. CHAR-NATIONAL gives the characters of the positions 1 to
*> 2000, or as many as there are: a greater argument is an argument error, and its declarative ends the loop. Each character, and at
*> the end the one of the figurative constant HIGH-VALUES, is put between the letters A and B in an item of three characters.
*>  WIDTH    each is one character, and the letters on its two sides stay in their places. In a set whose characters differ in
*>           width, as those of UTF-8 do, a wider one takes the place of the B.
*>  CONSTANT a constant of the byte length of the item is the number of elements of a table, so it is known at compile time. The table
*>           has as many bytes as the item has at runtime, and three times those of one character.
*> Fails if a character of the set takes another number of bytes than the letter A, or if the number is not the one of the compilation.
>>TURN EC-ARGUMENT-FUNCTION CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. S24NSIZE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 T PIC N(3).
01 ONE PIC N.
01 T-BYTES CONSTANT AS BYTE-LENGTH OF T.
01 AS-BYTES.
   05 A-BYTE PIC X OCCURS T-BYTES TIMES.
01 K PIC 9(5).
01 WRONG PIC 9(5) VALUE 0.
PROCEDURE DIVISION.
DECLARATIVES.
D-S SECTION.
    USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
D-P.
    RESUME AT LAST-P.
END DECLARATIVES.
MAIN-S SECTION.
MAIN-P.
    PERFORM VARYING K FROM 1 BY 1 UNTIL K > 2000
        MOVE FUNCTION CHAR-NATIONAL(K) TO ONE
        PERFORM CHECK-ONE
    END-PERFORM.
LAST-P.
    MOVE HIGH-VALUES TO ONE
    PERFORM CHECK-ONE
    IF K < 78 DISPLAY "FEWER CHARACTERS THAN THE REPERTOIRE" END-IF
    IF WRONG = 0 DISPLAY "WIDTH: ONE FOR ALL" ELSE DISPLAY "WIDTH: SEVERAL" END-IF
    IF FUNCTION BYTE-LENGTH(AS-BYTES) = FUNCTION BYTE-LENGTH(T)
            AND FUNCTION BYTE-LENGTH(AS-BYTES) = 3 * FUNCTION BYTE-LENGTH(N"A")
        DISPLAY "CONSTANT: THE LENGTH AT RUNTIME"
    ELSE
        DISPLAY "CONSTANT: ANOTHER LENGTH"
    END-IF
    STOP RUN.
CHECK-ONE.
    MOVE N"AAB" TO T
    MOVE ONE TO T(2:1)
    IF T(1:1) NOT = N"A" OR T(2:1) NOT = ONE OR T(3:1) NOT = N"B"
            OR FUNCTION BYTE-LENGTH(T) NOT = 3 * FUNCTION BYTE-LENGTH(ONE)
        ADD 1 TO WRONG
    END-IF.
