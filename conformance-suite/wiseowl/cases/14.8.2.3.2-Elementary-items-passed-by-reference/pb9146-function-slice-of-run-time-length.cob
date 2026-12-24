*>--- conformance-case
*> id: pb9146-function-slice-of-run-time-length
*> rules: [GR-14.8.2.3.2-L2.2]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB9146. A reference-modified item is "an elementary data item without the JUSTIFIED clause" of its own length, and of
*> the class, category and usage of the item it is a part of (8.4.3.3.4 GR5 and GR6).
*> A formal parameter of a fixed length takes a slice of that length. The length of this one is a data item, so it is not known at
*> compile time, when the rule applies (14.8.1).
IDENTIFICATION DIVISION.
FUNCTION-ID. N9146QF.
DATA DIVISION.
LINKAGE SECTION.
01 A PIC X(2).
01 R PIC 9.
PROCEDURE DIVISION USING BY REFERENCE A RETURNING R.
    MOVE 1 TO R
    GOBACK.
END FUNCTION N9146QF.
IDENTIFICATION DIVISION.
PROGRAM-ID. N9146QM.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    FUNCTION N9146QF.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N PIC 9 VALUE 2.
01 X PIC X(7) VALUE "abcdefg".
01 R PIC 9.
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION N9146QF (X (3:N)) TO R
    STOP RUN.
END PROGRAM N9146QM.
