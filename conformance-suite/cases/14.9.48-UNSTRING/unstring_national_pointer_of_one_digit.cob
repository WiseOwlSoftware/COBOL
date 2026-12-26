*>--- conformance-case
*> id: unstring_national_pointer_of_one_digit
*> rules: [SR-14.9.48.3-6, 2014-SR-14.9.44.2-6, 2002-SR-14.8.44.2-6, GR-14.9.48.4-11, 2014-GR-14.9.44.3-11,
*>    2002-GR-14.8.44.3-11]
*> accept: {from: 2002}
*> requires: [A.3-15]
*> source-format: free
*>---
*> §2023:14.9.48.3 SR6 (§2014:14.9.44.2, §2002:14.8.44.2): identifier-7 shall be "of sufficient size to contain a value
*> equal to 1 plus the size of the data item referenced by identifier-1". S has eight national character positions, so
*> the value is 9 and one digit is sufficient. A compiler that takes the size of S in bytes (16, so 17) refuses the
*> program. The first UNSTRING examines AB and the comma from position 1 and leaves 4; the second takes the rest, CD,EF,
*> from position 4 and leaves 9.
*> The third has no DELIMITED BY phrase, and "the number of characters examined is equal to the size of the current
*> receiving area" (§2014:14.9.44.3 GR11 b): R3 has three national character positions, so it takes AB and the comma and
*> leaves 4. A compiler that takes the size of R3 in bytes examines six and leaves 7.
IDENTIFICATION DIVISION.
PROGRAM-ID. UNSNPTR.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 S PIC N(8) VALUE N"AB,CD,EF".
01 R PIC N(5).
01 R3 PIC N(3).
01 P PIC 9 VALUE 1.
01 E PIC X.
PROCEDURE DIVISION.
MAIN-P.
    UNSTRING S DELIMITED BY N"," INTO R WITH POINTER P
    MOVE P TO E
    IF R = N"AB"
        DISPLAY "AB " E
    ELSE
        DISPLAY "WRONG " E
    END-IF
    UNSTRING S INTO R WITH POINTER P
    MOVE P TO E
    IF R = N"CD,EF"
        DISPLAY "CD,EF " E
    ELSE
        DISPLAY "WRONG " E
    END-IF
    MOVE 1 TO P
    UNSTRING S INTO R3 WITH POINTER P
    MOVE P TO E
    IF R3 = N"AB,"
        DISPLAY "AB, " E
    ELSE
        DISPLAY "WRONG " E
    END-IF
    STOP RUN.
