*>--- conformance-case
*> id: strongly_typed_group_as_alphanumeric_argument
*> rules: [AR-15.3-2, 2014-AR-15.3-2, 2002-AR-15.2-2]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:15.3 item 2 (§2014:15.3, §2002:15.2), Alphanumeric: "Strongly-
*> typed group items are treated as though they were of class and category
*> alphanumeric, unless they are prohibited as arguments of a function."
*> The rules of UPPER-CASE, REVERSE and LENGTH do not prohibit one.
*> SG holds "ab" and "12": the functions take its four characters as one
*> string. A compiler that refuses the group fails, as does one that takes
*> its first item alone.
IDENTIFICATION DIVISION.
PROGRAM-ID. STRGRP02.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 TDEF TYPEDEF STRONG.
    05 TX PIC X(2).
    05 TN PIC 9(2).
01 SG TYPE TDEF.
01 R PIC X(6).
01 E PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    MOVE "ab" TO TX OF SG
    MOVE 12 TO TN OF SG
    MOVE FUNCTION UPPER-CASE(SG) TO R
    DISPLAY "[" R "]"
    MOVE FUNCTION REVERSE(SG) TO R
    DISPLAY "[" R "]"
    MOVE FUNCTION LENGTH(SG) TO E
    DISPLAY "LENGTH " E
    STOP RUN.
