*>--- conformance-case
*> id: pb9345_sort_terminated_by_a_write_closes_the_giving_file
*> rules: [GR-14.9.40.4-9]
*> accept: [2002]
*> source-format: free
*>---
*> PB9345: §2002:14.8.36.3 GR8 c): "When this phase terminates, the file referenced
*> by file-name-3 is not in the open mode." At 2002 a WRITE statement without the
*> FILE phrase evaluates the SELECT WHEN clauses (§2002:13.16.49.3 GR1): the record Z
*> has status 45, a fatal exception condition that ends the SORT
*> (D-SORT-IMPLICIT-TRANSFERS (a)). The status stays in the FILE STATUS item, and the
*> file is closed: the OPEN that follows has 00 and not 41.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRTCLOS.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    ALPHABET STD IS STANDARD-1.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "srtclos.dat" ORGANIZATION SEQUENTIAL FILE STATUS FS.
    SELECT G ASSIGN TO "srtclosg.dat" ORGANIZATION SEQUENTIAL.
    SELECT RAW ASSIGN TO "srtclos.dat" ORGANIZATION SEQUENTIAL.
    SELECT S ASSIGN TO "srtclos.tmp".
DATA DIVISION.
FILE SECTION.
FD  F CODE-SET IS STD.
01  FR SELECT WHEN IS-A.
    05  PIC X.
        88  IS-A VALUE "A".
    05  PIC X(3).
FD  G.
01  GR PIC X(4).
FD  RAW.
01  RAW-REC PIC X(4).
SD  S.
01  S-REC PIC X(4).
WORKING-STORAGE SECTION.
01  FS PIC XX.
PROCEDURE DIVISION.
MAIN-S SECTION.
MAIN-P.
    OPEN OUTPUT RAW
    WRITE RAW-REC FROM "Aone"
    WRITE RAW-REC FROM "Ztwo"
    CLOSE RAW
    SORT S ON ASCENDING KEY S-REC INPUT PROCEDURE FEED-S GIVING F
    DISPLAY "SORT " FS
    OPEN INPUT F
    DISPLAY "OPEN " FS
    CLOSE F
    STOP RUN.
FEED-S SECTION.
FEED-P.
    RELEASE S-REC FROM "Ztwo"
    RELEASE S-REC FROM "Aone".
