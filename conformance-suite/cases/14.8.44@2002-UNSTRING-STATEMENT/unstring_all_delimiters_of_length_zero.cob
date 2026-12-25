*>--- conformance-case
*> id: unstring_all_delimiters_of_length_zero
*> rules: [2002-GR-14.8.44.3-9, 2014-GR-14.9.44.3-9, GR-14.9.48.4-9]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:14.9.48.4 GR9 (§2014:14.9.44.3 GR9, §2002:14.8.44.3 GR9): when every
*> delimiter is a zero-length item "it is as if the DELIMITED phrase were not
*> specified". T has no occurrence, so R1 and R2 take 2 and 4 characters
*> (GR11b). A compiler that keeps the phrase finds no delimiter, moves ABCDEF
*> to R1 and leaves R2 alone. With one occurrence, D, the delimiter counts: R1
*> takes ABC, cut to AB, and R2 takes EF.
IDENTIFICATION DIVISION.
PROGRAM-ID. UNSZLALL.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N PIC 9 VALUE 0.
01 T.
   05 E PIC X OCCURS 0 TO 5 DEPENDING ON N.
01 S PIC X(6) VALUE "ABCDEF".
01 R1 PIC X(2).
01 R2 PIC X(4).
01 P PIC 99 VALUE 1.
01 PE PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    UNSTRING S DELIMITED BY T INTO R1 R2 POINTER P
    MOVE P TO PE
    DISPLAY "[" R1 "][" R2 "]" PE
    MOVE 1 TO N P
    MOVE "D" TO E (1)
    UNSTRING S DELIMITED BY T INTO R1 R2 POINTER P
    MOVE P TO PE
    DISPLAY "[" R1 "][" R2 "]" PE
    STOP RUN.
