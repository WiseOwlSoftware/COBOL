*>--- conformance-case
*> id: pb9202_substitute_last_overlapping
*> rules: [RV-15.87.4-3]
*> accept: {from: 2023}
*> source-format: free
*>---
*> WiseOwl COBOL's determination D-SUBSTITUTE-LAST (docs/conformance/3): under
*> LAST the one occurrence replaced is the rightmost one, whether or not it
*> overlaps another, the occurrence FIND-STRING with LAST reports. 15.87.4 RV3
*> b: "only the last occurrence of argument-2 shall be substituted". "aaa"
*> holds "aa" at 1 and at 2; the last is at 2, so the first a stays: ab. FIRST
*> and the plain form are not affected: ba. Lines 1 to 4 are LAST in
*> alphanumeric, ANYCASE, national and national ANYCASE; line 5 has no overlap;
*> line 6 is FIRST and line 7 the plain form; line 8 is FIND-STRING; line 9 has
*> no occurrence; line 10 has a second pair, which does not touch what LAST
*> left.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9202A.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 S PIC X(5) VALUE "abABa".
01 P PIC 9.
PROCEDURE DIVISION.
MAIN-1.
    DISPLAY FUNCTION SUBSTITUTE("aaa" LAST "aa" "b")
    DISPLAY FUNCTION SUBSTITUTE(S ANYCASE LAST "ABA" "-")
    DISPLAY FUNCTION SUBSTITUTE(N"aaa" LAST N"aa" N"b")
    DISPLAY FUNCTION SUBSTITUTE(N"aAa" ANYCASE LAST N"AA" N"b")
    DISPLAY FUNCTION SUBSTITUTE("aabaa" LAST "aa" "c")
    DISPLAY FUNCTION SUBSTITUTE("aaa" FIRST "aa" "b")
    DISPLAY FUNCTION SUBSTITUTE("aaa" "aa" "b")
    MOVE FUNCTION FIND-STRING("aaa" "aa" LAST) TO P
    DISPLAY P
    DISPLAY FUNCTION SUBSTITUTE("aaa" LAST "ab" "c")
    DISPLAY FUNCTION SUBSTITUTE("aaa" LAST "aa" "b" "a" "c")
    STOP RUN.
