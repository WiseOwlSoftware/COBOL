*>--- conformance-case
*> id: suite23_key_without_alphabet_is_native
*> rules: [GR-12.4.5.7.4-4, GR-12.4.5.7.4-5]
*> accept: {from: 2023}
*> requires: [A.3-41]
*> source-format: free
*> portable: unverified
*>---
*> §2023:12.4.5.7.4: "4) If alphabet-name-1 is not specified in the file control entry, the native alphanumeric
*> collating sequence applies to any record keys of class alphanumeric, whether primary or alternate, not specified in
*> a key-level format of another COLLATING SEQUENCE clause. 5) If alphabet-name-2 is not specified in the file control
*> entry, the native national collating sequence applies to any record keys of class national, whether primary or
*> alternate, not specified in a key-level format of another COLLATING SEQUENCE clause."
*> "The equality or inequality is based on the collating sequence used for the file" (§2023:12.4.5.12.4 GR1). The
*> alphabets ONE-X and ONE-N give A and B one position, so that B is a duplicate of A (22) where they apply; in a
*> native sequence the two have two positions (00).
*>   F1: the file-level clause gives alphabet-name-2 only: its alphanumeric keys are native.
*>   F2: the file-level clause gives alphabet-name-1 only: its national keys are native.
*>   F3: a key-level clause names the prime key only: the alternate key is native, the prime key is not.
*> Fails if a key that no clause names takes the alphabet of the other class or of the other key: 22 for F1 or F2,
*> or for the alternate key of F3.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23KDEF.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    ALPHABET ONE-X FOR ALPHANUMERIC IS "A" ALSO "B"
    ALPHABET ONE-N FOR NATIONAL IS N"A" ALSO N"B".
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F1 ASSIGN TO "S23KDEF1.DAT" ORGANIZATION IS INDEXED ACCESS MODE IS RANDOM
        RECORD KEY IS K1 ALTERNATE RECORD KEY IS A1
        COLLATING SEQUENCE FOR NATIONAL IS ONE-N FILE STATUS IS ST.
    SELECT F2 ASSIGN TO "S23KDEF2.DAT" ORGANIZATION IS INDEXED ACCESS MODE IS RANDOM
        RECORD KEY IS K2 ALTERNATE RECORD KEY IS A2
        COLLATING SEQUENCE FOR ALPHANUMERIC IS ONE-X FILE STATUS IS ST.
    SELECT F3 ASSIGN TO "S23KDEF3.DAT" ORGANIZATION IS INDEXED ACCESS MODE IS RANDOM
        RECORD KEY IS K3 ALTERNATE RECORD KEY IS A3
        COLLATING SEQUENCE OF K3 IS ONE-X FILE STATUS IS ST.
DATA DIVISION.
FILE SECTION.
FD F1.
01 R1.
    05 K1 PIC X.
    05 A1 PIC X.
FD F2.
01 R2.
    05 K2 PIC N.
    05 A2 PIC N.
FD F3.
01 R3.
    05 K3 PIC X.
    05 A3 PIC X.
WORKING-STORAGE SECTION.
01 ST PIC XX VALUE "??".
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT F1 F2 F3
    MOVE "AA" TO R1
    WRITE R1 INVALID KEY CONTINUE END-WRITE
    MOVE "BB" TO R1
    WRITE R1 INVALID KEY CONTINUE END-WRITE
    DISPLAY "ALPHANUMERIC KEYS, NATIONAL ALPHABET " ST
    MOVE N"A" TO K2 A2
    WRITE R2 INVALID KEY CONTINUE END-WRITE
    MOVE N"B" TO K2 A2
    WRITE R2 INVALID KEY CONTINUE END-WRITE
    DISPLAY "NATIONAL KEYS, ALPHANUMERIC ALPHABET " ST
    MOVE "1A" TO R3
    WRITE R3 INVALID KEY CONTINUE END-WRITE
    MOVE "2B" TO R3
    WRITE R3 INVALID KEY CONTINUE END-WRITE
    DISPLAY "THE KEY THAT THE CLAUSE DOES NOT NAME " ST
    MOVE "AX" TO R3
    WRITE R3 INVALID KEY CONTINUE END-WRITE
    MOVE "BY" TO R3
    WRITE R3 INVALID KEY CONTINUE END-WRITE
    DISPLAY "THE KEY THAT THE CLAUSE NAMES " ST
    CLOSE F1 F2 F3
    STOP RUN.
