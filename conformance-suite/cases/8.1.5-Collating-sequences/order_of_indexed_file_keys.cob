*>--- conformance-case
*> id: order_of_indexed_file_keys
*> rules: [GR-8.1.5-p1, GR-8.1.5-p2]
*> accept: {from: 2023}
*> requires: [A.3-41]
*> source-format: free
*>---
*> §2023:8.1.5 p1: a collating sequence is also "for processing files with indexed organization", an alphanumeric one for record
*> keys described as usage display and a national one for those described as usage national; p2: a specific ordering is selected
*> "for indexed files, by specification of a locale or alphabet in a COLLATING SEQUENCE clause of the file control entry".
*> The clause names CBA for alphanumeric and N"BCA" for national keys; the program collating sequences are BAC and N"ACB". The
*> records A, B and C, each with its letter in both keys, are read in the order of the prime key (CBA) and then in that of the
*> alternate key (BCA), from the lowest key N"B" on.
*> Fails if the file is ordered by the native sequence (ABC twice), by the program's (BAC, ACB) or by one sequence for both keys.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23C8IDX.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
OBJECT-COMPUTER.
    PROGRAM COLLATING SEQUENCE FOR ALPHANUMERIC IS BAC FOR NATIONAL IS NACB.
SPECIAL-NAMES.
    ALPHABET CBA IS "C" "B" "A"
    ALPHABET BAC IS "B" "A" "C"
    ALPHABET NBCA FOR NATIONAL IS N"B" N"C" N"A"
    ALPHABET NACB FOR NATIONAL IS N"A" N"C" N"B".
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "S23C8IX"
        ORGANIZATION IS INDEXED
        ACCESS MODE IS DYNAMIC
        RECORD KEY IS KX
        ALTERNATE RECORD KEY IS KN
        COLLATING SEQUENCE FOR ALPHANUMERIC IS CBA FOR NATIONAL IS NBCA
        FILE STATUS IS FS.
DATA DIVISION.
FILE SECTION.
FD F.
01 R.
   05 KX PIC X.
   05 KN PIC N.
WORKING-STORAGE SECTION.
01 FS PIC XX.
01 ORDER-OUT PIC X(3).
01 P PIC 9.
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT F
    MOVE "A" TO KX
    MOVE N"A" TO KN
    WRITE R
    MOVE "C" TO KX
    MOVE N"C" TO KN
    WRITE R
    MOVE "B" TO KX
    MOVE N"B" TO KN
    WRITE R
    CLOSE F
    OPEN INPUT F
    PERFORM READ-THREE
    DISPLAY "DISPLAY KEY " ORDER-OUT
    MOVE N"B" TO KN
    START F KEY IS EQUAL TO KN
    PERFORM READ-THREE
    DISPLAY "NATIONAL KEY " ORDER-OUT
    CLOSE F
    STOP RUN.
READ-THREE.
    MOVE SPACES TO ORDER-OUT
    PERFORM VARYING P FROM 1 BY 1 UNTIL P > 3
        READ F NEXT RECORD
            AT END MOVE "-" TO ORDER-OUT(P:1)
            NOT AT END MOVE KX TO ORDER-OUT(P:1)
        END-READ
    END-PERFORM.
