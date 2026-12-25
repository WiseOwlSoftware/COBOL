*>--- conformance-case
*> id: bit_and_national_groups_as_arguments
*> rules: [AR-15.3-3, 2014-AR-15.3-3, 2002-AR-15.2-3, AR-15.3-9,
*>    2014-AR-15.3-8, 2002-AR-15.2-8]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:15.3 (§2014:15.3, §2002:15.2), Boolean: "A bit group item, a
*> boolean expression or literal, or an elementary boolean data item shall
*> be specified." National: "A national group item, a national literal, or
*> an elementary data item".
*> BG holds B"10" and B"110", as one boolean string B"10110", which is 22;
*> its length is 5 boolean positions. NG holds N"ab" and N"cde", as one
*> national string of 5 characters. A compiler that treats a group as
*> alphanumeric refuses INTEGER-OF-BOOLEAN of BG and DISPLAY-OF of NG
*> (§2023:15.45.3 AR1, §2023:15.26.3 AR1), or gives the length in
*> alphanumeric positions; one that takes the first item gives 2 and ab.
*> The boolean expression B"0110" B-OR B"0001" is B"0111", 7.
IDENTIFICATION DIVISION.
PROGRAM-ID. BNGRP02.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 BG GROUP-USAGE BIT.
    05 B1 PIC 1(2) VALUE B"10".
    05 B2 PIC 1(3) VALUE B"110".
01 NG GROUP-USAGE NATIONAL.
    05 N1 PIC N(2) VALUE N"ab".
    05 N2 PIC N(3) VALUE N"cde".
01 E PIC Z9.
01 R PIC X(5).
PROCEDURE DIVISION.
MAIN-P.
    COMPUTE E = FUNCTION INTEGER-OF-BOOLEAN(BG)
    DISPLAY "BIT GROUP " E
    COMPUTE E = FUNCTION LENGTH(BG)
    DISPLAY "BIT GROUP LENGTH " E
    COMPUTE E = FUNCTION INTEGER-OF-BOOLEAN(B2)
    DISPLAY "BOOLEAN ITEM " E
    COMPUTE E = FUNCTION INTEGER-OF-BOOLEAN(B"0110" B-OR B"0001")
    DISPLAY "BOOLEAN EXPRESSION " E
    MOVE FUNCTION DISPLAY-OF(NG) TO R
    DISPLAY "NATIONAL GROUP " R
    COMPUTE E = FUNCTION LENGTH(NG)
    DISPLAY "NATIONAL GROUP LENGTH " E
    MOVE FUNCTION DISPLAY-OF(N2) TO R
    DISPLAY "NATIONAL ITEM " R
    MOVE FUNCTION DISPLAY-OF(N"fgh") TO R
    DISPLAY "NATIONAL LITERAL " R
    STOP RUN.
