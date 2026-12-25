*>--- conformance-case
*> id: standard_compare_by_class_table_and_level
*> rules: [2002-RV-15.5-T22.64, 2014-RV-15.6-T22.73, RV-15.6-T21.79]
*> accept: {from: 2002}
*> requires: [A.3-25, A.4.9]
*> source-format: free
*>---
*> Table 21 of §2023:15.6 (table 22 of §2014:15.6 and §2002:15.5) lists for
*> STANDARD-COMPARE an alphabetic, alphanumeric or national argument-1 and
*> argument-2, an ordering-name and an integer level: "A character
*> indicating the result of comparing argument-1 to argument-2 using the
*> ordering specified by argument-3 at the comparison level specified by
*> argument-4".
*> Without an ordering-name the table is the default one of ISO/IEC 14651.
*> It tells the letters b and c apart at level 1, and a small from a
*> capital letter at level 3 only: at level 1 "b" and "B" are equal, and at
*> the highest level, taken when argument-4 is left out, they are not. The
*> order of the named table OT is its own, so the program shows what holds
*> in each: a value and itself are equal at level 1, and the two orders of
*> two operands give opposite answers.
*> A compiler that ignores the level says that b and B differ at level 1,
*> or that they are equal at each; one that compares character codes the
*> same; one that always says "=" shows it for b and c.
IDENTIFICATION DIVISION.
PROGRAM-ID. STDCMP02.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    ORDER TABLE OT IS SUITE-ORDER-TABLE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 AB PIC A(2) VALUE "ab".
01 XB PIC X(2) VALUE "ab".
01 XC PIC X(2) VALUE "ac".
01 XBC PIC X(2) VALUE "aB".
01 NB PIC N(2) VALUE N"ab".
01 NC PIC N(2) VALUE N"ac".
01 L PIC 9 VALUE 1.
01 C PIC X.
01 D PIC X.
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION STANDARD-COMPARE(XB XC) TO C
    DISPLAY "b c " C
    MOVE FUNCTION STANDARD-COMPARE(XC AB) TO C
    DISPLAY "c b " C
    MOVE FUNCTION STANDARD-COMPARE(AB XC) TO C
    DISPLAY "b c ALPHABETIC " C
    MOVE FUNCTION STANDARD-COMPARE(NB NC) TO C
    DISPLAY "b c NATIONAL " C
    MOVE FUNCTION STANDARD-COMPARE(NC XB) TO C
    DISPLAY "c b NATIONAL AND ALPHANUMERIC " C
    MOVE FUNCTION STANDARD-COMPARE(XB XC 1) TO C
    DISPLAY "b c LEVEL 1 " C
    MOVE FUNCTION STANDARD-COMPARE(XB XBC L) TO C
    DISPLAY "b B LEVEL 1 " C
    IF FUNCTION STANDARD-COMPARE(XB XBC 3) = "="
        DISPLAY "b B LEVEL 3 EQUAL"
    ELSE
        DISPLAY "b B LEVEL 3 DIFFERENT"
    END-IF
    IF FUNCTION STANDARD-COMPARE(XB XBC) = "="
        DISPLAY "b B HIGHEST LEVEL EQUAL"
    ELSE
        DISPLAY "b B HIGHEST LEVEL DIFFERENT"
    END-IF
    MOVE FUNCTION STANDARD-COMPARE(XB AB OT 1) TO C
    DISPLAY "b b BY OT AT LEVEL 1 " C
    MOVE FUNCTION STANDARD-COMPARE(XB XC OT) TO C
    MOVE FUNCTION STANDARD-COMPARE(XC XB OT) TO D
    IF (C = "<" AND D = ">") OR (C = ">" AND D = "<")
        OR (C = "=" AND D = "=")
        DISPLAY "OT GIVES ONE ORDER"
    ELSE
        DISPLAY "OT GIVES " C D
    END-IF
    STOP RUN.
