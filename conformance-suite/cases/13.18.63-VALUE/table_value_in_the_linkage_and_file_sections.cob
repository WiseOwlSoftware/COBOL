*>--- conformance-case
*> id: table_value_in_the_linkage_and_file_sections
*> rules: [GR-13.18.63.4-11]
*> accept: {from: 2023}
*> source-format: free
*>---
*> §2023:13.18.63.4 GR11: "General rules 1, 2, 3, 4, 5, 6, 7, 8, and 10
*> above apply." So for the VALUE clause of a table GR3 holds, "In the
*> linkage section, VALUE clauses take effect only during the execution of
*> an explicit or implicit INITIALIZE statement", and GR2, "In the file
*> section, VALUE clauses take effect only during the execution of an
*> INITIALIZE statement."
*> The argument holds points when the program is called and still holds
*> them on entry: a compiler that gives the linkage item its values at the
*> call shows AABB there. After the INITIALIZE statement the first two
*> elements have the values of the clause and the third, for which it
*> specifies none, keeps its points. The record of the file gets known
*> content first, for its initial value is undefined. A compiler that
*> ignores the clause in one of the sections shows points after its
*> INITIALIZE statement.
IDENTIFICATION DIVISION.
PROGRAM-ID. TBVLINKF.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "tbvlinkf.dat".
DATA DIVISION.
FILE SECTION.
FD  F.
01  R.
    05  RE PIC X(2) OCCURS 3 VALUES "AA" "BB" FROM (1) TO (2).
WORKING-STORAGE SECTION.
01  A PIC X(6) VALUE "......".
PROCEDURE DIVISION.
MAIN-P.
    CALL "TBVLINKS" USING A
    DISPLAY "ARGUMENT [" A "]"
    OPEN OUTPUT F
    MOVE ALL "." TO R
    INITIALIZE R ALL TO VALUE
    DISPLAY "RECORD   [" R "]"
    CLOSE F
    STOP RUN.
END PROGRAM TBVLINKF.
IDENTIFICATION DIVISION.
PROGRAM-ID. TBVLINKS.
DATA DIVISION.
LINKAGE SECTION.
01  L.
    05  LE PIC X(2) OCCURS 3 VALUES "AA" "BB" FROM (1) TO (2).
PROCEDURE DIVISION USING L.
MAIN-P.
    DISPLAY "ON ENTRY [" L "]"
    INITIALIZE L ALL TO VALUE
    GOBACK.
END PROGRAM TBVLINKS.
