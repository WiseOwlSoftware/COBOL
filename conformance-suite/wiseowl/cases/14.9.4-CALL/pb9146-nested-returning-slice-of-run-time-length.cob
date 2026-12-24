*>--- conformance-case
*> id: pb9146-nested-returning-slice-of-run-time-length
*> rules: [SR-14.9.4.3-25]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB9146. A reference-modified item is "an elementary data item without the JUSTIFIED clause" of its own length, and of
*> the class, category and usage of the item it is a part of (8.4.3.3.4 GR5 and GR6).
*> A returning item of a fixed length is returned into a slice of that length. The length of this one is a data item, so it is not
*> known at compile time, when the rule applies (14.8.1).
IDENTIFICATION DIVISION.
PROGRAM-ID. N9146YM.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N PIC 9 VALUE 2.
01 X PIC X(7) VALUE "abcdefg".
PROCEDURE DIVISION.
MAIN-P.
    CALL "N9146YS" AS NESTED RETURNING X (3:N)
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. N9146YS.
DATA DIVISION.
LINKAGE SECTION.
01 A PIC X(2).
PROCEDURE DIVISION RETURNING A.
    MOVE "ab" TO A
    GOBACK.
END PROGRAM N9146YS.
END PROGRAM N9146YM.
