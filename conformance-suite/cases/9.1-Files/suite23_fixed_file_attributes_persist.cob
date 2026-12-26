*>--- conformance-case
*> id: suite23_fixed_file_attributes_persist
*> rules: [GR-9.1.6-p1, GR-12.4.5.6.4-3, GR-9.1.7.4-p3, GR-9.1.11-p2,
*>    GR-9.1.7.4-p1, 2002-GR-9.1.7.3-p1, 2014-GR-9.1.7.3-p1]
*> accept: {from: 2002}
*> requires: [A.3-32]
*> source-format: free
*>---
*> §2023:9.1.6: "A physical file has several attributes that apply to the file at the time it is created and
*> cannot be changed throughout the lifetime of the file. The primary attribute is the organization of the
*> file, that describes its logical structure. ... Other fixed attributes of the physical file provided through
*> COBOL are prime record key, alternate record keys, SUPPRESS WHEN attribute, ...". §2023:12.4.5.6.4 GR3: "The
*> data description of data-name-1 or data-name-2 as well as their relative location within a record shall be
*> the same as that used when the physical file was created. The number of alternate record keys for the file
*> shall also be the same as that used when the physical file was created." §2023:9.1.7.4: "When the DUPLICATES
*> phrase is specified in the ALTERNATE RECORD KEY clause, the value of a particular alternate record key need
*> not be unique within the file."
*> FM creates the file with a prime key, an alternate key with duplicates and an alternate key without. FS,
*> with the same attributes, opens it i-o in a later OPEN and adds to it. Then FM reads by each of the three
*> keys, among them the record that FS added, and WRITE applies the attributes of both alternate keys:
*> status 02 for a value that DUPLICATES allows, 22 for one it does not (§2023:9.1.13.2, 9.1.13.5).
*> What an OPEN with other attributes does is the implementor's to validate (§2023:14.9.27.4 GR10).
*> §2002:9.1.7.3, §2014:9.1.7.3: "For each key data item defined for the records of a file, an index is maintained",
*> so the READ by the second alternate key, M-ONE, finds the record of its value.
*> Fails if a key, its place, its number or its DUPLICATES phrase is lost or changed after the file was
*> created: a READ by that key then finds no record or another one, or WRITE sets another status.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23FIXA.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT FM ASSIGN TO "S23FIXA.DAT" ORGANIZATION IS INDEXED ACCESS MODE IS DYNAMIC
        RECORD KEY IS M-KEY
        ALTERNATE RECORD KEY IS M-DUP WITH DUPLICATES
        ALTERNATE RECORD KEY IS M-ONE
        FILE STATUS IS ST-M.
    SELECT FS ASSIGN TO "S23FIXA.DAT" ORGANIZATION IS INDEXED ACCESS MODE IS DYNAMIC
        RECORD KEY IS S-KEY
        ALTERNATE RECORD KEY IS S-DUP WITH DUPLICATES
        ALTERNATE RECORD KEY IS S-ONE
        FILE STATUS IS ST-S.
DATA DIVISION.
FILE SECTION.
FD FM.
01 M-REC.
    05 M-KEY PIC X(3).
    05 M-DUP PIC X(2).
    05 M-ONE PIC X(2).
FD FS.
01 S-REC.
    05 S-KEY PIC X(3).
    05 S-DUP PIC X(2).
    05 S-ONE PIC X(2).
WORKING-STORAGE SECTION.
01 ST-M PIC XX VALUE "??".
01 ST-S PIC XX VALUE "??".
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT FM
    MOVE "001D1U1" TO M-REC
    WRITE M-REC INVALID KEY DISPLAY "001 REFUSED" END-WRITE
    CLOSE FM
    OPEN I-O FS
    DISPLAY "REOPENED " ST-S
    MOVE "002D1U2" TO S-REC
    WRITE S-REC INVALID KEY DISPLAY "002 REFUSED" END-WRITE
    DISPLAY "DUPLICATE ALLOWED " ST-S
    MOVE "003D3U1" TO S-REC
    WRITE S-REC
        INVALID KEY DISPLAY "DUPLICATE REFUSED " ST-S
        NOT INVALID KEY DISPLAY "DUPLICATE WRITTEN " ST-S
    END-WRITE
    CLOSE FS
    OPEN INPUT FM
    MOVE "002" TO M-KEY
    READ FM KEY IS M-KEY INVALID KEY DISPLAY "NO KEY 002" END-READ
    DISPLAY "PRIME " M-REC
    MOVE "U2" TO M-ONE
    READ FM KEY IS M-ONE INVALID KEY DISPLAY "NO KEY U2" END-READ
    DISPLAY "UNIQUE " M-REC
    MOVE "D1" TO M-DUP
    READ FM KEY IS M-DUP INVALID KEY DISPLAY "NO KEY D1" END-READ
    DISPLAY "DUPLICATE " M-REC
    READ FM NEXT RECORD AT END DISPLAY "NO SECOND D1" END-READ
    DISPLAY "DUPLICATE " M-REC
    CLOSE FM
    STOP RUN.
