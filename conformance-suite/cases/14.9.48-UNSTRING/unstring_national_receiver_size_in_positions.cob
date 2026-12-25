*>--- conformance-case
*> id: unstring_national_receiver_size_in_positions
*> rules: [GR-14.9.48.4-11, 2014-GR-14.9.44.3-11, 2002-GR-14.8.44.3-11]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:14.9.48.4 GR11 b) (§2014:14.9.44.3, §2002:14.8.44.3): "If the DELIMITED BY phrase is not specified, the number of
*> characters examined is equal to the size of the current receiving area." and "Size is defined as number of character
*> positions". R1 and R2 have three national character positions each, so ABC and DEF are taken, P goes from 1 to 7, and
*> G and H are left over: ON OVERFLOW. A compiler that takes the size in bytes examines six characters for R1: R2 is GH,
*> P is 9 and there is no overflow.
IDENTIFICATION DIVISION.
PROGRAM-ID. UNSNRSZ.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 S PIC N(8) VALUE N"ABCDEFGH".
01 R1 PIC N(3).
01 R2 PIC N(3).
01 P PIC 99 VALUE 1.
01 E PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    UNSTRING S INTO R1 R2 WITH POINTER P
        ON OVERFLOW DISPLAY "OVERFLOW"
        NOT ON OVERFLOW DISPLAY "NO OVERFLOW"
    END-UNSTRING
    IF R1 = N"ABC" DISPLAY "R1 ABC" ELSE DISPLAY "R1 WRONG" END-IF
    IF R2 = N"DEF" DISPLAY "R2 DEF" ELSE DISPLAY "R2 WRONG" END-IF
    MOVE P TO E
    DISPLAY "P " E
    STOP RUN.
