*>--- conformance-case
*> id: alternate_keys_equal_in_the_collating_sequence
*> rules: [GR-12.4.5.6.4-4, 2014-GR-12.4.4.5.3-4, 2002-GR-12.3.4.5.3-4]
*> accept: {from: 2002}
*> requires: [A.3-41]
*> source-format: free
*>---
*> §2023:12.4.5.6.4 GR4 (§2014:12.4.4.5.3 GR4 and §2002:12.3.4.5.3 GR4 the same): with the DUPLICATES phrase the value of an
*> alternate record key may be that of another record, without it it may not, and "The equality or inequality is based on the
*> collating sequence used for the file according to the rules for a relation condition." In the sequence FOLD, A and a have one
*> position, and B and b. ONE has no DUPLICATES phrase and SOME-K has it; both are ordered by FOLD, and NAT by the native sequence.
*> Record 2 has aB in ONE after Ab: equal, so the WRITE is an invalid key, status 22. Record 3 has a in SOME-K after A: equal and
*> allowed, status 02; its aB in NAT after Ab is not equal there. Record 4 has no equal key, status 00.
*> Fails if the characters themselves are compared in ONE or SOME-K, or if FOLD is applied to NAT.
IDENTIFICATION DIVISION.
PROGRAM-ID. S02AKEQ.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    ALPHABET FOLD IS "A" ALSO "a" "B" ALSO "b".
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "S02AKEQ.DAT" ORGANIZATION IS INDEXED ACCESS MODE IS RANDOM
        RECORD KEY IS PK
        ALTERNATE RECORD KEY IS ONE
        ALTERNATE RECORD KEY IS SOME-K WITH DUPLICATES
        ALTERNATE RECORD KEY IS NAT
        COLLATING SEQUENCE OF ONE SOME-K IS FOLD
        FILE STATUS IS ST.
DATA DIVISION.
FILE SECTION.
FD F.
01 R.
   05 PK PIC X.
   05 ONE PIC X(2).
   05 SOME-K PIC X.
   05 NAT PIC X(2).
WORKING-STORAGE SECTION.
01 ST PIC XX.
01 W-K PIC X.
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT F
    MOVE "1AbAAb" TO R
    PERFORM PUT-P
    MOVE "2aBBBB" TO R
    PERFORM PUT-P
    MOVE "3BBaaB" TO R
    PERFORM PUT-P
    MOVE "4BAbAB" TO R
    PERFORM PUT-P
    CLOSE F
    STOP RUN.
PUT-P.
    MOVE PK TO W-K
    WRITE R
        INVALID KEY DISPLAY W-K " INVALID KEY " ST
        NOT INVALID KEY DISPLAY W-K " WRITTEN " ST
    END-WRITE.
