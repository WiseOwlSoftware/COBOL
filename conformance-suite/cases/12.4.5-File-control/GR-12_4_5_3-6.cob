*>--- conformance-case
*> id: GR-12_4_5_3-6
*> rules: [GR-12.4.5.3-6]
*> accept: {from: 2023}
*> source-format: free
*> portable: unverified
*>---
*> §2023:12.4.5.3 GR6: "If no COLLATING SEQUENCE clause is specified: a) the collating sequence for alphanumeric
*> record keys, both primary and alternate, is the native alphanumeric collating sequence; b) the collating
*> sequence for national record keys, both primary and alternate, is the native national collating sequence."
*> "The equality or inequality is based on the collating sequence used for the file" (§2023:12.4.5.12.4 GR1). The
*> program collating sequences give A and B one position (ALSO), so A = B in a relation condition of this
*> program; in a native sequence they have two. So the record B is written after the record A with 00, by the
*> prime and by the alternate key, of alphanumeric (XF) and of national class (NF).
*> Fails if the program collating sequence is used for a key without a COLLATING SEQUENCE clause: B is then a
*> duplicate of A (22).
IDENTIFICATION DIVISION.
PROGRAM-ID. S23KNAT.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
OBJECT-COMPUTER.
    PROGRAM COLLATING SEQUENCE FOR ALPHANUMERIC IS ONE-X FOR NATIONAL IS ONE-N.
SPECIAL-NAMES.
    ALPHABET ONE-X FOR ALPHANUMERIC IS "A" ALSO "B"
    ALPHABET ONE-N FOR NATIONAL IS N"A" ALSO N"B".
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT XF ASSIGN TO "S23KNATX.DAT" ORGANIZATION IS INDEXED ACCESS MODE IS RANDOM
        RECORD KEY IS X-KEY ALTERNATE RECORD KEY IS X-ALT FILE STATUS IS ST.
    SELECT NF ASSIGN TO "S23KNATN.DAT" ORGANIZATION IS INDEXED ACCESS MODE IS RANDOM
        RECORD KEY IS N-KEY ALTERNATE RECORD KEY IS N-ALT FILE STATUS IS ST.
DATA DIVISION.
FILE SECTION.
FD XF.
01 X-REC.
    05 X-KEY PIC X.
    05 X-ALT PIC X.
FD NF.
01 N-REC.
    05 N-KEY PIC N.
    05 N-ALT PIC N.
WORKING-STORAGE SECTION.
01 ST PIC XX VALUE "??".
01 XA PIC X VALUE "A".
01 NA PIC N VALUE N"A".
PROCEDURE DIVISION.
MAIN-P.
    IF XA = "B" AND NA = N"B"
        DISPLAY "ONE POSITION IN THE PROGRAM"
    ELSE
        DISPLAY "TWO POSITIONS IN THE PROGRAM"
    END-IF
    OPEN OUTPUT XF NF
    MOVE "AA" TO X-REC
    WRITE X-REC INVALID KEY CONTINUE END-WRITE
    DISPLAY "ALPHANUMERIC A " ST
    MOVE "BB" TO X-REC
    WRITE X-REC INVALID KEY CONTINUE END-WRITE
    DISPLAY "ALPHANUMERIC B " ST
    MOVE N"A" TO N-KEY N-ALT
    WRITE N-REC INVALID KEY CONTINUE END-WRITE
    DISPLAY "NATIONAL A " ST
    MOVE N"B" TO N-KEY N-ALT
    WRITE N-REC INVALID KEY CONTINUE END-WRITE
    DISPLAY "NATIONAL B " ST
    CLOSE XF NF
    STOP RUN.
