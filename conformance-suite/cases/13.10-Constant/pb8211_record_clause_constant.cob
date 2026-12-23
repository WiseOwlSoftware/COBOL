*>--- conformance-case
*> id: pb8211_record_clause_constant
*> rules: [SR-13.10.3-2, 2002-SR-13.9.2-2, 2014-SR-13.10.2-2, 2002-FMT-13.16.41.1, FMT-13.18.43.2]
*> accept: {from: 2002}
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB8211. "constant-name-1 may be used anywhere that a format specifies a literal of the class and category of
*> constant-name-1" (§2002:13.9.2 SR2, §2014:13.10.2 SR2, §2023:13.10.3 SR2), and an integer-n of a format is an integer literal
*> (§2002:5.4, §2014:5.5, §2023:5.5).
*> RECORD without CONTAINS, IS or CHARACTERS prints integer-1 alone, and RECORD KEY is another clause, of the file control entry.
*> The files are written and read back: a record of LEN characters in F, one of LEN-2 in G, whose BLOCK clause precedes the RECORD
*> clause, and the record of H varies between LOW and LEN. Why it can fail: the word after RECORD is read as the data-name of a
*> RECORD KEY clause and the file description entry is refused.
IDENTIFICATION DIVISION.
PROGRAM-ID. P8211R.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "p8211f.dat".
    SELECT G ASSIGN TO "p8211g.dat".
    SELECT H ASSIGN TO "p8211h.dat".
DATA DIVISION.
FILE SECTION.
FD F RECORD LEN.
01 F-REC PIC X(10).
FD G BLOCK LEN CHARACTERS RECORD LEN-2 CHARACTERS.
01 G-REC PIC X(5).
FD H RECORD LOW TO LEN.
01 H-SHORT PIC X(3).
01 H-LONG  PIC X(10).
WORKING-STORAGE SECTION.
01 LEN   CONSTANT AS 10.
01 LEN-2 CONSTANT AS 5.
01 LOW   CONSTANT AS 3.
PROCEDURE DIVISION.
MAIN.
    OPEN OUTPUT F G H.
    MOVE "ABCDEFGHIJ" TO F-REC H-LONG.
    MOVE "KLMNO" TO G-REC.
    WRITE F-REC. WRITE G-REC. WRITE H-LONG.
    CLOSE F G H.
    MOVE SPACES TO F-REC G-REC H-LONG.
    OPEN INPUT F G H.
    READ F. READ G. READ H.
    DISPLAY F-REC "|" G-REC "|" H-LONG "|".
    CLOSE F G H.
    STOP RUN.
