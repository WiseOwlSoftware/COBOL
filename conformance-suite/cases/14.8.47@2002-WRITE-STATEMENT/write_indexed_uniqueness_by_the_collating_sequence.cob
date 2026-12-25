*>--- conformance-case
*> id: write_indexed_uniqueness_by_the_collating_sequence
*> rules: [2002-GR-14.8.47.3-31, 2014-GR-14.9.47.3-32, 2014-GR-14.9.47.3-38,
*>    GR-14.9.51.4-42, 2002-GR-14.8.47.3-37]
*> accept: {from: 2002}
*> requires: [A.3-41]
*> source-format: free
*>---
*> §2023:14.9.51.4 GR42 (§2014:14.9.47.3 GR32 and GR38, §2002:14.8.47.3 GR31):
*> the comparison that ensures the uniqueness of a key uses the collating
*> sequence of the file. In the alphabet CI a and A hold one position, b and B
*> another.
*> The prime key AA equals the key aa of the first record and the alternate key
*> B1 equals its b1, so both are duplicates, status 22. A compiler that
*> compares the characters by their code writes all four records.
IDENTIFICATION DIVISION.
PROGRAM-ID. WRIXUNIQ.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    ALPHABET CI IS "a" ALSO "A", "b" ALSO "B".
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT X ASSIGN TO "wrixuniq.dat" ORGANIZATION IS INDEXED
        ACCESS MODE IS RANDOM RECORD KEY IS K
        ALTERNATE RECORD KEY IS AK
        COLLATING SEQUENCE IS CI FILE STATUS IS S.
DATA DIVISION.
FILE SECTION.
FD X.
01 XR.
   05 K PIC X(2).
   05 AK PIC X(2).
WORKING-STORAGE SECTION.
01 S PIC XX.
01 W-R.
   05 W-K PIC X(2).
   05 W-AK PIC X(2).
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT X
    MOVE "aab1" TO XR
    PERFORM PUT
    MOVE "AAb2" TO XR
    PERFORM PUT
    MOVE "bbB1" TO XR
    PERFORM PUT
    MOVE "bbb3" TO XR
    PERFORM PUT
    CLOSE X
    STOP RUN.
PUT.
    MOVE XR TO W-R
    WRITE XR
        INVALID KEY DISPLAY W-K " " W-AK " INVALID KEY " S
        NOT INVALID KEY DISPLAY W-K " " W-AK " WRITTEN " S
    END-WRITE.
