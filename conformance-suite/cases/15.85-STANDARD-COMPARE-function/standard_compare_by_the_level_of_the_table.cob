*>--- conformance-case
*> id: standard_compare_by_the_level_of_the_table
*> rules: [FMT-15.85.2, RV-15.85.4-1, RV-15.85.4-4, RV-15.85.4-5,
*>    2014-RV-15.79.3-4, 2002-RV-15.69.3-4, 2002-RV-15.69.3-5,
*>    2014-AR-15.79.2-4, AR-15.85.3-4, 2014-RV-15.79.3-5,
*>    2002-RV-15.69.3-1, 2014-RV-15.79.3-1]
*> accept: {from: 2002}
*> requires: [A.3-25, A.4.9]
*> source-format: free
*>---
*> STANDARD-COMPARE compares by the default ordering table, which ISO/IEC
*> 14651 gives, at the level of argument-4: a and A differ at the third
*> level, not at the first two; the hyphen counts at the fourth alone.
*> The accent of NX"00E9", the letter e with an acute accent, counts at the
*> second level: it equals e at the first and is greater at the second.
*> Without argument-4 the highest level is used (§2023:15.85.4 RV1), so
*> a-b and ab differ.
*> Trailing spaces are truncated, alphanumeric and national ones, but an operand of spaces keeps one
*> (§2023:15.85.4 RV4): it equals an operand of one space, and is greater
*> than one without any character, because the space counts at the fourth
*> level. A compiler that truncates all spaces gives = there. A leading
*> space is not truncated and counts at the fourth level, so " ab" and "ab"
*> differ (LEADING). The named
*> table is any that the implementor supplies, so with it only operands
*> that are the same are compared.
IDENTIFICATION DIVISION.
PROGRAM-ID. STCLEVEL.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    ORDER TABLE OT IS SUITE-ORDER-TABLE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 SP5 PIC X(5) VALUE SPACES.
01 N0 PIC 9 VALUE 0.
01 NOTHING.
   05 C OCCURS 0 TO 5 DEPENDING ON N0 PIC X.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "LEVEL 1     " FUNCTION STANDARD-COMPARE("a" "A" 1)
    DISPLAY "LEVEL 2     " FUNCTION STANDARD-COMPARE("a" "A" 2)
    DISPLAY "LEVEL 3     " FUNCTION STANDARD-COMPARE("a" "A" 3)
    DISPLAY "ACCENT 1    " FUNCTION STANDARD-COMPARE(N"e" NX"00E9" 1)
    DISPLAY "ACCENT 2    " FUNCTION STANDARD-COMPARE(N"e" NX"00E9" 2)
    DISPLAY "HYPHEN 3    " FUNCTION STANDARD-COMPARE("a-b" "ab" 3)
    DISPLAY "HYPHEN 4    " FUNCTION STANDARD-COMPARE("a-b" "ab" 4)
    DISPLAY "HYPHEN      " FUNCTION STANDARD-COMPARE("a-b" "ab")
    DISPLAY "TRAILING    " FUNCTION STANDARD-COMPARE("ab  " "ab")
    DISPLAY "NATIONAL    " FUNCTION STANDARD-COMPARE(N"ab  " N"ab")
    IF FUNCTION STANDARD-COMPARE(" ab" "ab") = "="
        DISPLAY "LEADING     DROPPED"
    ELSE
        DISPLAY "LEADING     KEPT"
    END-IF
    DISPLAY "SPACES      " FUNCTION STANDARD-COMPARE(SP5 " ")
    DISPLAY "NOTHING     " FUNCTION STANDARD-COMPARE(SP5 NOTHING)
    DISPLAY "TABLE       " FUNCTION STANDARD-COMPARE("ab" "ab" OT)
    DISPLAY "TABLE LEVEL " FUNCTION STANDARD-COMPARE("ab" "ab" OT 1)
    STOP RUN.
