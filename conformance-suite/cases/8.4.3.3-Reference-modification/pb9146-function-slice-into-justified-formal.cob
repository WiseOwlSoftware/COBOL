*>--- conformance-case
*> id: pb9146-function-slice-into-justified-formal
*> rules: [GR-8.4.3.3.4-6, 2002-GR-8.4.2.3.3-6, 2014-GR-8.4.2.3.3-6]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB9146. A reference-modified item is "an elementary data item without the JUSTIFIED clause" of its own length, and of
*> the class, category and usage of the item it is a part of (8.4.3.3.4 GR5 and GR6).
*> The formal parameter has the JUSTIFIED clause and the slice has not, so the two do not have the same clauses (14.8.2.3.2).
IDENTIFICATION DIVISION.
FUNCTION-ID. N9146JF.
DATA DIVISION.
LINKAGE SECTION.
01 A PIC X(2) JUSTIFIED RIGHT.
01 R PIC 9.
PROCEDURE DIVISION USING BY REFERENCE A RETURNING R.
    MOVE 1 TO R
    GOBACK.
END FUNCTION N9146JF.
IDENTIFICATION DIVISION.
PROGRAM-ID. N9146JM.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    FUNCTION N9146JF.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC X(7) JUSTIFIED RIGHT VALUE "abcdefg".
01 R PIC 9.
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION N9146JF (X (3:2)) TO R
    STOP RUN.
END PROGRAM N9146JM.
