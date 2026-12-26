*>--- conformance-case
*> id: rewrite_random_and_alternate_key_collating
*> rules: [2002-GR-14.8.33.3-24, 2014-GR-14.9.33.3-24, GR-14.9.35.4-25]
*> accept: {from: 2002}
*> requires: [A.3-32, A.3-34, A.3-35, A.3-41]
*> source-format: free
*>---
*> The file has the collating sequence CI, in which a and A are one place, then b and B, and so on. §2002:14.8.33.3 GR24
*> (§2014:14.9.33.3 GR24, §2023:14.9.35.4 GR25): "The comparison for equality for record keys is based on the collating sequence
*> for the file according to the rules for a relation condition." The access mode is dynamic, and the alternate key has no
*> DUPLICATES phrase. The file holds a, b and c, each with its own letter as the alternate key. The five REWRITE statements:
*> 1  The prime key C is equal to that of the record c, which is replaced: 00.
*> 2  The prime key B finds b, and the alternate key A is equal to that of the record a: 22, item c).
*> 3  No record has a prime key equal to E: 23, item b).
*> 4  The prime key A finds a, and the alternate key A is that of the record replaced itself: 00.
*> 5  The prime key b is that of the record b as written, and the alternate key D is equal to d, that of the third record: 22.
*> The records then show that 2, 3 and 5 changed nothing. Each line begins with the digit of its record, 4 to 8.
*> A compiler that compares the prime key by its characters gives 23 in 1, 2 and 4; one that compares only the alternate key so
*> gives 00 in 2 and 5.
IDENTIFICATION DIVISION.
PROGRAM-ID. RWRALTCOL.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    ALPHABET CI IS "a" ALSO "A" "b" ALSO "B" "c" ALSO "C" "d" ALSO "D" "e" ALSO "E".
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "rwraltcol.dat" ORGANIZATION IS INDEXED ACCESS MODE IS DYNAMIC RECORD KEY IS K
        ALTERNATE RECORD KEY IS AK
        COLLATING SEQUENCE IS CI FILE STATUS IS ST.
DATA DIVISION.
FILE SECTION.
FD F.
01 R.
   05 K PIC X.
   05 AK PIC X.
   05 N PIC X.
WORKING-STORAGE SECTION.
01 ST PIC XX.
01 E PIC X VALUE "N".
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT F
    MOVE "aa1" TO R PERFORM WRITE-R
    MOVE "bb2" TO R PERFORM WRITE-R
    MOVE "cc3" TO R PERFORM WRITE-R
    CLOSE F
    OPEN I-O F
    MOVE "Cd4" TO R PERFORM REWRITE-R
    MOVE "BA5" TO R PERFORM REWRITE-R
    MOVE "Ee6" TO R PERFORM REWRITE-R
    MOVE "AA7" TO R PERFORM REWRITE-R
    MOVE "bD8" TO R PERFORM REWRITE-R
    CLOSE F
    OPEN INPUT F
    PERFORM UNTIL E = "Y"
        READ F NEXT RECORD
            AT END MOVE "Y" TO E
            NOT AT END DISPLAY "RECORD " N
        END-READ
    END-PERFORM
    CLOSE F
    STOP RUN.
WRITE-R.
    WRITE R
        INVALID KEY DISPLAY "WRITE INVALID " ST
    END-WRITE.
REWRITE-R.
    REWRITE R
        INVALID KEY DISPLAY N " INVALID " ST
        NOT INVALID KEY DISPLAY N " REWRITTEN " ST
    END-REWRITE.
