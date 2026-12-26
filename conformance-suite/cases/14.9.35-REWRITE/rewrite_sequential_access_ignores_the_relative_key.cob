*>--- conformance-case
*> id: rewrite_sequential_access_ignores_the_relative_key
*> rules: [GR-14.9.35.4-21, 2014-GR-14.9.33.3-20, 2002-GR-14.8.33.3-20, GR-14.9.35.4-5, 2014-GR-14.9.33.3-4,
*>    2002-GR-14.8.33.3-4]
*> accept: {from: 2002}
*> requires: [A.3-32, A.3-35]
*> source-format: free
*>---
*> §2023:14.9.35.4 GR21 (§2014:14.9.33.3 GR20, §2002:14.8.33.3 GR20): "For a file accessed in either random or dynamic access
*> mode, the operating environment logically replaces the record identified by the relative key data item". GR5
*> (§2014:14.9.33.3 GR4, §2002:14.8.33.3 GR4), for sequential access: "the operating environment logically replaces the
*> record that was accessed by the READ statement."
*> The access mode is sequential and the file has a relative key data item. After the READ of record 2 the program moves 3 to
*> it, so the item names CCCC and the last READ gave BBBB. The REWRITE replaces record 2. A runtime that takes the record of
*> the relative key for each file that has one replaces CCCC.
IDENTIFICATION DIVISION.
PROGRAM-ID. RWSEQRK.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "rwseqrk.dat"
        ORGANIZATION IS RELATIVE ACCESS MODE IS SEQUENTIAL
        RELATIVE KEY IS RK
        FILE STATUS IS FS.
DATA DIVISION.
FILE SECTION.
FD F.
01 R PIC X(4).
WORKING-STORAGE SECTION.
01 FS PIC XX.
01 RK PIC 9(2).
01 RKE PIC Z9.
PROCEDURE DIVISION.
M1.
    OPEN OUTPUT F
    MOVE "AAAA" TO R
    WRITE R
    MOVE "BBBB" TO R
    WRITE R
    MOVE "CCCC" TO R
    WRITE R
    CLOSE F
    OPEN I-O F
    PERFORM READ-ONE
    PERFORM READ-ONE
    MOVE 3 TO RK
    MOVE "NEW2" TO R
    REWRITE R
    DISPLAY "REWRITE " FS
    CLOSE F
    OPEN INPUT F
    PERFORM READ-ONE 4 TIMES
    CLOSE F
    STOP RUN.
READ-ONE.
    READ F NEXT RECORD
        AT END DISPLAY "READ " FS
        NOT AT END
            MOVE RK TO RKE
            DISPLAY "READ " FS " " R " " RKE
    END-READ.
