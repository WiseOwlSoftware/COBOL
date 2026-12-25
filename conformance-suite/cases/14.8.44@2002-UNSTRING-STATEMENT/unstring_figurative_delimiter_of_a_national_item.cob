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
*> NM holds the two characters AB twice between 1 and 2. With ALL, "two or more contiguous occurrences of literal-1"
*> count as one, and one is moved to D1: 1 and 2 are the only fields. D1 has room for ABAB,
*> which a compiler that moves every occurrence leaves there. A compiler
*> whose ALL skips the repeats of a single character only finds an empty field between them.
IDENTIFICATION DIVISION.
PROGRAM-ID. UNSFIGN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 NS PIC N(6) VALUE N"AB  CD".
01 NZ PIC N(6) VALUE N"E00FGH".
01 NM PIC N(6) VALUE N"1ABAB2".
01 R1 PIC N(3).
01 R2 PIC N(3).
01 R3 PIC N(3).
01 D1 PIC N(4).
PROCEDURE DIVISION.
MAIN-P.
    MOVE N"***" TO R1 R2 R3
    UNSTRING NS DELIMITED BY SPACE INTO R1 DELIMITER IN D1 R2 R3
    IF R1 = N"AB " DISPLAY "SPACE: AB" END-IF
    IF R2 = N"   " DISPLAY "SPACE: EMPTY" END-IF
    IF R3 = N"CD " DISPLAY "SPACE: CD" END-IF
    IF D1 = N"    " DISPLAY "SPACE: DELIMITER" END-IF
    MOVE N"***" TO R1 R2 R3
    UNSTRING NZ DELIMITED BY ZERO INTO R1 DELIMITER IN D1 R2 R3
    IF R1 = N"E  " DISPLAY "ZERO: E" END-IF
    IF R2 = N"   " DISPLAY "ZERO: EMPTY" END-IF
    IF R3 = N"FGH" DISPLAY "ZERO: FGH" END-IF
    IF D1 = N"0   " DISPLAY "ZERO: DELIMITER" END-IF
    MOVE N"***" TO R1 R2 R3
    MOVE N"****" TO D1
    UNSTRING NM DELIMITED BY ALL N"AB" INTO R1 DELIMITER IN D1 R2 R3
    IF R1 = N"1  " DISPLAY "ALL: 1" END-IF
    IF R2 = N"2  " DISPLAY "ALL: 2" END-IF
    IF R3 = N"***" DISPLAY "ALL: UNCHANGED" END-IF
    IF D1 = N"AB  " DISPLAY "ALL: ONE DELIMITER" END-IF
    STOP RUN.
