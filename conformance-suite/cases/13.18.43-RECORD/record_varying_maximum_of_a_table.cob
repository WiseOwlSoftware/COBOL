*>--- conformance-case
*> id: record_varying_maximum_of_a_table
*> rules: [GR-13.18.43.4-8, 2014-GR-13.18.43.3-8, 2002-GR-13.16.41.3-8,
*>    GR-13.18.43.4-3, 2014-GR-13.18.43.3-3, 2002-GR-13.16.41.3-3,
*>    GR-13.18.38.4-9, 2014-GR-13.18.38.3-9, 2002-GR-13.16.36.3-9]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:13.18.43.4 GR8: "The number of bytes associated with a record
*> description is determined by the sum of the number of bytes in all
*> elementary data items excluding redefinitions and renamings" b) "The
*> maximum number of table elements described in the record is used" The
*> rule is §2014:13.18.43.3 GR8 and §2002:13.16.41.3 GR8.
*> The clause names no integer, so the greatest size is 1 + 4 times 2 = 9
*> bytes (GR10). A compiler that sums the minimum or the present number of
*> elements, 5 bytes, refuses the first WRITE. A WRITE of a record of a
*> size the clause does not allow is unsuccessful, status 44 (GR14).
IDENTIFICATION DIVISION.
PROGRAM-ID. RECMAX8.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "recmax8.dat" ORGANIZATION SEQUENTIAL FILE STATUS FS.
DATA DIVISION.
FILE SECTION.
FD  F RECORD IS VARYING IN SIZE DEPENDING ON L.
01  R.
    05  C PIC 9.
    05  T PIC XX OCCURS 2 TO 4 DEPENDING ON C.
WORKING-STORAGE SECTION.
01  FS PIC XX.
01  L PIC 99.
01  E PIC Z9.
PROCEDURE DIVISION.
DECLARATIVES.
SIZE-ERROR SECTION.
    USE AFTER STANDARD EXCEPTION PROCEDURE ON F.
SIZE-ERROR-P.
    DISPLAY "SIZE " E " " FS
    STOP RUN.
END DECLARATIVES.
MAIN SECTION.
MAIN-P.
    OPEN OUTPUT F
    MOVE "2AABB" TO R
    MOVE 9 TO L E
    WRITE R
    DISPLAY "SIZE " E " " FS
    MOVE "2AABB" TO R
    MOVE 10 TO L E
    WRITE R
    DISPLAY "SIZE " E " " FS
    STOP RUN.
