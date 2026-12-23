*>--- conformance-case
*> id: open_no_rewind_positions_at_beginning
*> rules: [GR-14.9.27.4-12, GR-14.9.27.4-11]
*> accept: {from: 2002}
*> source-format: free
*>---
*> 14.9.27.4 GR12 a): without EXTEND or NO REWIND the OPEN positions the file at its beginning: the second OPEN INPUT
*> reads record 1 again although the first pass stopped after record 1. A disk file does not take NO REWIND: GR11, the
*> phrase is ignored and the status is 07; the file is at its beginning (GR14).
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
