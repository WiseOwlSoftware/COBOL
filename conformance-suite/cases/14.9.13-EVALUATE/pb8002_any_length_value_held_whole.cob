*>--- conformance-case
*> id: pb8002_any_length_value_held_whole
*> rules: [GR-14.9.13.4-3, GR-14.9.13.4-2, GR-14.9.25.4-1, GR-13.18.2.4-1,
*>    GR-8.4.3.2.4-2, 2014-GR-14.9.12.3-3, 2014-GR-14.9.12.3-2,
*>    2014-GR-14.9.24.3-1, 2014-GR-13.18.2.3-1, 2002-GR-14.8.12.3-3,
*>    2002-GR-14.8.12.3-2, 2002-GR-14.8.24.3-1, 2002-GR-13.16.2.3-1,
*>    2014-GR-8.4.2.2.3-2, 2002-GR-8.4.2.2.3-2]
*> accept: {from: 2002}
*> source-format: free
*> portable: unverified
*>---
*> An ANY LENGTH item is "treated as though there were n repetitions of the picture symbol in the character-string in its PICTURE clause,
*> where n is the length of the corresponding argument" (§2023:13.18.2.4 GR1 b, §2014:13.18.2.3 GR1 b, §2002:13.16.2.3 GR1 b), so its value is all n
*> positions wherever a statement evaluates it once and reads it later:
*> 1. a MOVE moves its content to EACH receiver (§2023:14.9.25.4 GR1, §2014:14.9.24.3 GR1, §2002:14.8.24.3 GR1);
*> 2. to 5. a selection subject "is assigned the value and class of the data item" (§2023:14.9.13.4 GR3 a, §2014:14.9.12.3 GR3 a,
*>    §2002:14.8.12.3 GR3 a), alphanumeric, national and boolean, against a value and a range;
*> 6. an argument is evaluated in its place in the list (§2023:8.4.3.2.4 GR2, §2014:8.4.2.2.3 GR2), before the function after it changes the argument.
*> Why it can fail: the PICTURE clause names one position, and an item of that description holds one.
IDENTIFICATION DIVISION.
FUNCTION-ID. PB8002A.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC X(3) EXTERNAL.
LINKAGE SECTION.
01 R PIC X.
PROCEDURE DIVISION RETURNING R.
    MOVE "zzz" TO A
    MOVE "a" TO R
    GOBACK.
END FUNCTION PB8002A.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8002B.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    FUNCTION PB8002A.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC X(3) EXTERNAL.
01 N PIC N(3) VALUE N"xyz".
01 B PIC 1(4) VALUE B"1010".
PROCEDURE DIVISION.
MAIN.
    MOVE "abc" TO A
    CALL "PB8002C" USING A N B
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8002C.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W1 PIC X(3).
01 W2 PIC X(3).
LINKAGE SECTION.
01 A PIC X ANY LENGTH.
01 N PIC N ANY LENGTH.
01 B PIC 1 ANY LENGTH.
PROCEDURE DIVISION USING A N B.
MAIN.
    MOVE A TO W1 W2
    DISPLAY "1 " W1 " " W2
    EVALUATE A WHEN "xyz" DISPLAY "2 NO" WHEN "abc" DISPLAY "2 YES" WHEN OTHER DISPLAY "2 OTHER" END-EVALUATE
    EVALUATE N WHEN N"abc" DISPLAY "3 NO" WHEN N"xyz" DISPLAY "3 YES" WHEN OTHER DISPLAY "3 OTHER" END-EVALUATE
    EVALUATE B WHEN B"0000" DISPLAY "4 NO" WHEN B"1010" DISPLAY "4 YES" WHEN OTHER DISPLAY "4 OTHER" END-EVALUATE
    EVALUATE A WHEN "a" DISPLAY "5 NO" WHEN "abb" THRU "abd" DISPLAY "5 YES" WHEN OTHER DISPLAY "5 OTHER" END-EVALUATE
    MOVE FUNCTION MAX(A PB8002A) TO W1
    DISPLAY "6 " W1 " " A
    GOBACK.
END PROGRAM PB8002C.
END PROGRAM PB8002B.
