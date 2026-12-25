*>--- conformance-case
*> id: unstring_figurative_delimiter_of_a_national_item
*> rules: [2002-GR-14.8.44.3-7, 2014-GR-14.9.44.3-7, GR-14.9.48.4-7,
*>    2002-GR-14.8.44.3-11, GR-14.9.48.4-11]
*> accept: {from: 2002}
*> requires: [A.4.12]
*> source-format: free
*>---
*> §2023:14.9.48.4 GR7 (§2014:14.9.44.3 GR7, §2002:14.8.44.3 GR7): a figurative
*> constant used as the delimiter stands for one character, a national one when
*> identifier-1 is national.
*> NS holds AB, two spaces and CD. The delimiter is one national space, so the
*> second space ends an empty field: AB, spaces, CD. In NZ the delimiter is one
*> national zero. A compiler that takes an alphanumeric space or zero finds no
*> delimiter in the national characters and moves the whole item to R1; one
*> that takes the constant to fill the item shows neither EMPTY line.
IDENTIFICATION DIVISION.
PROGRAM-ID. UNSFIGN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 NS PIC N(6) VALUE N"AB  CD".
01 NZ PIC N(6) VALUE N"E00FGH".
01 R1 PIC N(3).
01 R2 PIC N(3).
01 R3 PIC N(3).
01 D1 PIC N(2).
PROCEDURE DIVISION.
MAIN-P.
    MOVE N"***" TO R1 R2 R3
    UNSTRING NS DELIMITED BY SPACE INTO R1 DELIMITER IN D1 R2 R3
    IF R1 = N"AB " DISPLAY "SPACE: AB" END-IF
    IF R2 = N"   " DISPLAY "SPACE: EMPTY" END-IF
    IF R3 = N"CD " DISPLAY "SPACE: CD" END-IF
    IF D1 = N"  " DISPLAY "SPACE: DELIMITER" END-IF
    MOVE N"***" TO R1 R2 R3
    UNSTRING NZ DELIMITED BY ZERO INTO R1 DELIMITER IN D1 R2 R3
    IF R1 = N"E  " DISPLAY "ZERO: E" END-IF
    IF R2 = N"   " DISPLAY "ZERO: EMPTY" END-IF
    IF R3 = N"FGH" DISPLAY "ZERO: FGH" END-IF
    IF D1 = N"0 " DISPLAY "ZERO: DELIMITER" END-IF
    STOP RUN.
