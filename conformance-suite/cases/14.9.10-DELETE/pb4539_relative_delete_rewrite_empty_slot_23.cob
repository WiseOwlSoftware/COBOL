*>--- conformance-case
*> id: pb4539_relative_delete_rewrite_empty_slot_23
*> rules: [GR-14.9.10.4-4, GR-14.9.35.4-21, 2014-GR-14.9.33.3-20, 2014-GR-14.9.9.3-4]
*> accept: {from: 2014}
*> requires: [A.3-31, A.3-32, A.3-35]
*> source-format: free
*>---
*> kb/Work PB4539, PB4613. Fails on the fault that record is of: RELATIVE file: DELETE and REWRITE of a deleted or empty slot
*> return status 00 instead of 23.
*> §2023:14.9.10.4 4): for a relative file in random or dynamic access the DELETE "logically removes from the physical file
*> that record identified by the content of the relative key data item"; "If the physical file does not contain the record
*> specified by the key, the invalid key condition exists" (the same sentence closes §2023:14.9.10.4 3) and 4)).
*> §2023:14.9.35.4 21): the REWRITE "logically replaces the record identified by the relative key data item"; "If the file
*> does not contain the record specified by the key, the invalid key condition exists." §2023:14.9.35.4 21) continues: "the
*> I-O status in the rewrite file connector is set to the invalid key condition '23'" (DELETE's invalid key condition for a
*> missing record is the same status). After the first DELETE record 1 no longer exists, so the second DELETE and the REWRITE
*> are invalid key conditions and the READ finds no record. These rules are in the 2014 edition (relative files are a 1985
*> feature, no change listed in `docs/VERSION_CHANGE_REFERENCE.md`).
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4539FN.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "reldel.dat"
        ORGANIZATION IS RELATIVE
        ACCESS MODE IS RANDOM
        RELATIVE KEY IS RK
        FILE STATUS IS FS.
DATA DIVISION.
FILE SECTION.
FD F.
01 R PIC X(4).
WORKING-STORAGE SECTION.
01 RK PIC 9(3) VALUE 0.
01 FS PIC XX VALUE SPACES.
PROCEDURE DIVISION.
    OPEN OUTPUT F
    MOVE 1 TO RK
    MOVE "AAAA" TO R
    WRITE R
    CLOSE F
    OPEN I-O F
    DELETE F RECORD
    DISPLAY "DELETE 1   " FS
    DELETE F RECORD
    DISPLAY "DELETE 2   " FS
    MOVE "BBBB" TO R
    REWRITE R
    DISPLAY "REWRITE    " FS
    READ F
    DISPLAY "READ       " FS
    CLOSE F
    STOP RUN.
