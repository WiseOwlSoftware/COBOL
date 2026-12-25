*>--- conformance-case
*> id: record_varying_size_without_redefinitions_and_renamings
*> rules: [GR-13.18.43.4-8, 2014-GR-13.18.43.3-8, 2002-GR-13.16.41.3-8, 2002-SR-13.16.22.2-2, 2014-SR-13.18.24.2-2, SR-13.18.24.3-2]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:13.18.43.4 GR8: "The number of bytes associated with a record
*> description is determined by the sum of the number of bytes in all
*> elementary data items excluding redefinitions and renamings" The rule is
*> §2014:13.18.43.3 GR8 and §2002:13.16.41.3 GR8.
*> The clause names no integer, so the least and the greatest size are both
*> 3 + 4 = 7 bytes (GR9 and GR10). A compiler that adds the redefinition
*> (11 bytes) or the renaming (14) refuses the first WRITE. A WRITE of a
*> record of a size the clause does not allow is unsuccessful, status 44
*> (GR14).
IDENTIFICATION DIVISION.
PROGRAM-ID. RECRED8.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "recred8.dat" ORGANIZATION SEQUENTIAL FILE STATUS FS.
DATA DIVISION.
FILE SECTION.
FD  F RECORD IS VARYING IN SIZE DEPENDING ON L.
01  R.
    05  A PIC XXX.
    05  B PIC XXXX.
    05  B-NUM REDEFINES B PIC 9999.
    66  A-AND-B RENAMES A THRU B.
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
    MOVE "ABC1234" TO R
    MOVE 7 TO L E
    WRITE R
    DISPLAY "SIZE " E " " FS
    MOVE 8 TO L E
    WRITE R
    DISPLAY "SIZE " E " " FS
    STOP RUN.
