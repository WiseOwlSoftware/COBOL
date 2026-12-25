*>--- conformance-case
*> id: bytes_of_a_character
*> rules: [GR-8.1.2-1, GR-8.1.2-3, GR-8.1.2-p6, 2002-GR-8.1.1-1, 2014-GR-8.1.1-1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:8.1.2 p6: "The COBOL specification is independent of the encoding used to represent a computer's coded character set",
*> except (GR1) that the number of bytes "shall be the same for all characters in that coded character set; the number of bytes
*> shall be determined at compile time", and (GR3) that the number for a national character "shall be equal to or greater than"
*> the alphanumeric one. The numbers themselves are the implementor's: they are compared, never shown.
*>  UNIFORM  each of the 81 characters of C has as many bytes as the first; C has 81 times as many.
*>  FIRST    the characters at the two ends of the native sequence, LOW-VALUE and HIGH-VALUE, take one position each as well: in an
*>           item of three, the character after them is at position 3. In a set whose characters differ in width, as UTF-8 has them,
*>           the basic characters have one byte and the last character has more.
*>  COMPILE  the constant WIDTH, whose value is fixed when the program is compiled, is what BYTE-LENGTH gives at run time.
*>  NATIONAL a national character has at least as many bytes as an alphanumeric one, and N-ITEM as many for each of its 5.
*>  LENGTHS  are numbers of characters whatever the bytes of a character: 81 and 5.
*> Fails if a character's bytes depend on the character, be it one outside the 81, are not the compile-time number, are more than a national character's,
*> or are what LENGTH counts.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23C8BYT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 C.
   05 C1 PIC X(26) VALUE "ABCDEFGHIJKLMNOPQRSTUVWXYZ".
   05 C2 PIC X(26) VALUE "abcdefghijklmnopqrstuvwxyz".
   05 C3 PIC X(29) VALUE "0123456789 +-*/=$,;.'()><&:_""".
01 ONE PIC X VALUE "A".
01 WIDTH CONSTANT AS BYTE-LENGTH OF ONE.
01 N-ONE PIC N.
01 N-ITEM PIC N(5).
01 I PIC 99.
01 T-LOW PIC X(3).
01 T-HIGH PIC X(3).
01 UNEQUAL PIC 99 VALUE 0.
01 E PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    PERFORM VARYING I FROM 1 BY 1 UNTIL I > 81
        IF FUNCTION BYTE-LENGTH(C(I:1)) NOT = FUNCTION BYTE-LENGTH(ONE) ADD 1 TO UNEQUAL END-IF
    END-PERFORM
    IF UNEQUAL = 0 AND FUNCTION BYTE-LENGTH(C) = 81 * FUNCTION BYTE-LENGTH(ONE)
        DISPLAY "UNIFORM"
    ELSE
        DISPLAY "NOT UNIFORM"
    END-IF
    MOVE SPACES TO T-LOW T-HIGH
    STRING "A" LOW-VALUE "B" DELIMITED BY SIZE INTO T-LOW
    STRING "A" HIGH-VALUE "B" DELIMITED BY SIZE INTO T-HIGH
    IF T-LOW(1:1) = "A" AND T-LOW(2:1) = LOW-VALUE AND T-LOW(3:1) = "B"
            AND T-HIGH(1:1) = "A" AND T-HIGH(2:1) = HIGH-VALUE AND T-HIGH(3:1) = "B"
        DISPLAY "FIRST AND LAST"
    ELSE
        DISPLAY "FIRST OR LAST WIDER"
    END-IF
    IF FUNCTION BYTE-LENGTH(ONE) = WIDTH DISPLAY "COMPILE TIME" ELSE DISPLAY "NOT THE COMPILE-TIME NUMBER" END-IF
    IF FUNCTION BYTE-LENGTH(N-ONE) >= FUNCTION BYTE-LENGTH(ONE)
            AND FUNCTION BYTE-LENGTH(N-ITEM) = 5 * FUNCTION BYTE-LENGTH(N-ONE)
        DISPLAY "NATIONAL NOT SMALLER"
    ELSE
        DISPLAY "NATIONAL WRONG"
    END-IF
    MOVE FUNCTION LENGTH(C) TO E
    DISPLAY "LENGTH " E
    MOVE FUNCTION LENGTH(N-ITEM) TO E
    DISPLAY "LENGTH " E
    STOP RUN.
