*>--- conformance-case
*> id: write_indexed_collating_and_suppress_2023
*> rules: [GR-14.9.51.4-35, GR-14.9.51.4-41, GR-14.9.35.4-25]
*> accept: {from: 2023}
*> requires: [A.3-32, A.3-34, A.3-35, A.3-41]
*> source-format: free
*> portable: unverified
*>---
*> The file has the collating sequence CI, in which a and A are one place, then b and B, then c and C, then d and D.
*> §2023:14.9.51.4 GR35: "The comparison used for ensuring uniqueness, for ordering records, or for suppressing records in the
*> physical file is based on the collating sequence for the file". GR41: where the alternate key is the suppressed value, "the
*> access path to the record using this alternate record key shall not be provided", and "Any number of records may have the
*> same alternate key value equal to its key suppression value without requiring the DUPLICATES phrase".
*> The alternate key is suppressed when "d". The keys c, A, a, B, D are written: a is the A of before in CI, so it has 22.
*> The alternate keys of c and B are "d" and "D", both the suppressed value, so B is no duplicate; that of D is "A". Key e has
*> the alternate key "a", which is that of D: 22. §2023:14.9.35.4 GR25: REWRITE of a key C finds the record c, equal in CI, of
*> the key e, which no record has, gives 23, and of b with the alternate key of A, "b" and "B" being equal, gives 22.
*> The records then come in the order of CI by the prime key, and only those not suppressed by the alternate one.
*> Fails if case separates two keys, if the native order shows, or if a suppressed record is found by the alternate key.
IDENTIFICATION DIVISION.
PROGRAM-ID. WRIXCOL23.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    ALPHABET CI IS "a" ALSO "A" "b" ALSO "B" "c" ALSO "C" "d" ALSO "D" "e" ALSO "E".
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "wrixcol.dat" ORGANIZATION IS INDEXED ACCESS MODE IS DYNAMIC RECORD KEY IS K
        ALTERNATE RECORD KEY IS AK SUPPRESS WHEN "d"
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
01 E PIC X.
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT F
    MOVE "cd1" TO R PERFORM WRITE-R
    MOVE "Ab2" TO R PERFORM WRITE-R
    MOVE "ac3" TO R PERFORM WRITE-R
    MOVE "BD4" TO R PERFORM WRITE-R
    MOVE "DA5" TO R PERFORM WRITE-R
    MOVE "ea6" TO R PERFORM WRITE-R
    CLOSE F
    OPEN I-O F
    MOVE "Cd7" TO R PERFORM REWRITE-R
    MOVE "ed8" TO R PERFORM REWRITE-R
    MOVE "bB9" TO R PERFORM REWRITE-R
    CLOSE F
    OPEN INPUT F
    MOVE "N" TO E
    PERFORM UNTIL E = "Y"
        READ F NEXT RECORD
            AT END MOVE "Y" TO E
            NOT AT END DISPLAY "PRIME " N
        END-READ
    END-PERFORM
    MOVE "A" TO AK
    START F KEY IS EQUAL TO AK
        INVALID KEY DISPLAY "NO A"
    END-START
    MOVE "N" TO E
    PERFORM UNTIL E = "Y"
        READ F NEXT RECORD
            AT END MOVE "Y" TO E
            NOT AT END DISPLAY "ALTERNATE " N
        END-READ
    END-PERFORM
    MOVE "d" TO AK
    READ F KEY IS AK
        INVALID KEY DISPLAY "SUPPRESSED " ST
        NOT INVALID KEY DISPLAY "FOUND " N
    END-READ
    CLOSE F
    STOP RUN.
WRITE-R.
    WRITE R
        INVALID KEY DISPLAY "WRITE INVALID " ST
        NOT INVALID KEY DISPLAY "WRITTEN " ST
    END-WRITE.
REWRITE-R.
    REWRITE R
        INVALID KEY DISPLAY "REWRITE INVALID " ST
        NOT INVALID KEY DISPLAY "REWRITTEN " ST
    END-REWRITE.
