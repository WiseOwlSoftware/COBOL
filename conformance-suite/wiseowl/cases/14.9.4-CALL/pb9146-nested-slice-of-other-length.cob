*>--- conformance-case
*> id: pb9146-nested-slice-of-other-length
*> rules: [SR-14.9.4.3-25]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB9146. A reference-modified item is "an elementary data item without the JUSTIFIED clause" of its own length, and of
*> the class, category and usage of the item it is a part of (8.4.3.3.4 GR5 and GR6).
*> The slice has 3 positions and the formal parameter 2, so their PICTURE clauses are not the same (14.8.2.3.2).
IDENTIFICATION DIVISION.
PROGRAM-ID. N9146WM.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N PIC 9 VALUE 2.
01 X PIC X(7) VALUE "abcdefg".
PROCEDURE DIVISION.
MAIN-P.
    CALL "N9146WS" AS NESTED USING X (3:3)
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. N9146WS.
DATA DIVISION.
LINKAGE SECTION.
01 A PIC X(2).
PROCEDURE DIVISION USING BY REFERENCE A.
    DISPLAY A
    GOBACK.
END PROGRAM N9146WS.
END PROGRAM N9146WM.
