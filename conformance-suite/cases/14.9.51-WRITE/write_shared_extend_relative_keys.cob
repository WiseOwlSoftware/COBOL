*>--- conformance-case
*> id: write_shared_extend_relative_keys
*> rules: [GR-14.9.51.4-31, 2014-GR-14.9.47.3-28, 2002-GR-14.8.47.3-27,
*>    GR-14.9.27.4-22]
*> accept: {from: 2002}
*> requires: [A.3-34, A.4.7]
*> source-format: free
*>---
*> §2023:14.9.51.4 GR31: "If two or more file connectors for a relative file add records by sharing the file after opening it in
*> extend mode, the relative key values returned are ascending, but not necessarily consecutive."
*> RA and RB each add two records behind SEED, in turn. The numbers are the implementation's within the rule, so they are not
*> shown: each key is above 1 and above the earlier key of its connector, and a READ by each returned key finds the record written.
*> Fails if a key is not ascending, or if a record of one connector replaces that of another or is lost.
IDENTIFICATION DIVISION.
PROGRAM-ID. SHEXTREL.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT RS ASSIGN TO "shextr.dat" ORGANIZATION RELATIVE ACCESS DYNAMIC RELATIVE KEY IS KS FILE STATUS IS S0.
    SELECT RA ASSIGN TO "shextr.dat" ORGANIZATION RELATIVE ACCESS SEQUENTIAL RELATIVE KEY IS KA
        SHARING WITH ALL OTHER LOCK MODE MANUAL FILE STATUS IS SA.
    SELECT RB ASSIGN TO "shextr.dat" ORGANIZATION RELATIVE ACCESS SEQUENTIAL RELATIVE KEY IS KB
        SHARING WITH ALL OTHER LOCK MODE MANUAL FILE STATUS IS SB.
DATA DIVISION.
FILE SECTION.
FD RS. 01 RS-R PIC X(4).
FD RA. 01 RA-R PIC X(4).
FD RB. 01 RB-R PIC X(4).
WORKING-STORAGE SECTION.
01 S0 PIC XX.
01 SA PIC XX.
01 SB PIC XX.
01 KS PIC 9(4).
01 KA PIC 9(4).
01 KB PIC 9(4).
01 KA1 PIC 9(4).
01 KB1 PIC 9(4).
PROCEDURE DIVISION.
MAIN-P.
    MOVE 1 TO KS
    OPEN OUTPUT RS MOVE "SEED" TO RS-R WRITE RS-R CLOSE RS
    OPEN EXTEND RA OPEN EXTEND RB
    MOVE "A001" TO RA-R WRITE RA-R MOVE KA TO KA1
    MOVE "B001" TO RB-R WRITE RB-R MOVE KB TO KB1
    MOVE "A002" TO RA-R WRITE RA-R
    MOVE "B002" TO RB-R WRITE RB-R
    DISPLAY "WRITES " SA " " SB
    CLOSE RA RB
    IF KA1 > 1 AND KB1 > 1 AND KA > KA1 AND KB > KB1 DISPLAY "KEYS ASCEND" ELSE DISPLAY "KEYS WRONG" END-IF
    OPEN INPUT RS
    MOVE 1 TO KS PERFORM SHOW-R
    MOVE KA1 TO KS PERFORM SHOW-R
    MOVE KB1 TO KS PERFORM SHOW-R
    MOVE KA TO KS PERFORM SHOW-R
    MOVE KB TO KS PERFORM SHOW-R
    CLOSE RS
    STOP RUN.
SHOW-R.
    READ RS INVALID KEY DISPLAY "NO RECORD" NOT INVALID KEY DISPLAY RS-R END-READ.
