*>--- conformance-case
*> id: open_no_rewind_positions_at_beginning
*> rules: [GR-14.9.27.4-11, GR-14.9.27.4-14,
*>    DOC-A.3-33]
*> accept: {from: 2002}
*> requires: [A.3-33]
*> source-format: free
*>---
*> §2023:14.9.27.4 GR14 (§2014:14.9.26.3 GR12, §2002:14.8.26.3 GR12): OPEN INPUT of a sequential file sets the file position
*> indicator to 1, so the second OPEN INPUT reads record 1 again although the first pass stopped after record 1. A disk file
*> does not take NO REWIND: the phrase is ignored and the status is 07 (GR11), and the file is at its beginning as before.
IDENTIFICATION DIVISION.
PROGRAM-ID. OPNREW.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT A ASSIGN TO "opnrew.dat" FILE STATUS ST.
DATA DIVISION.
FILE SECTION.
FD A.
01 AR PIC X(2).
WORKING-STORAGE SECTION.
01 ST PIC XX.
PROCEDURE DIVISION.
    OPEN OUTPUT A
    WRITE AR FROM "r1"
    WRITE AR FROM "r2"
    CLOSE A
    OPEN INPUT A
    READ A
    DISPLAY AR
    CLOSE A
    OPEN INPUT A
    DISPLAY ST
    READ A
    DISPLAY AR
    CLOSE A
    OPEN INPUT A WITH NO REWIND
    DISPLAY ST
    READ A
    DISPLAY AR
    CLOSE A
    STOP RUN.
