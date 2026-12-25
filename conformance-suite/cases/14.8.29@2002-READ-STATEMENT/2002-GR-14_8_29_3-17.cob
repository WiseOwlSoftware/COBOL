*>--- conformance-case
*> id: 2002-GR-14_8_29_3-17
*> rules: [2002-GR-14.8.29.3-17, 2014-GR-14.9.29.3-18, GR-14.9.30.4-20, 2002-GR-14.8.29.3-16,
*>    2014-GR-14.9.29.3-17, 2014-DOC-A.3-33, GR-14.9.30.4-19]
*> accept: {from: 2002}
*> requires: [A.3-39]
*> source-format: free
*>---
*> §2002:14.8.29.3 GR17: "If the PREVIOUS phrase is specified, the physical file associated with the file connector
*> referenced by file-name-1 shall be a single reel/unit mass storage file." The relative file of this program is such a
*> file. After a random READ statement of record 3, READ PREVIOUS gives record 2, record 1 and then the at end
*> condition, status 10. That a file of several reels or units, or one that is no mass storage file, may not be read so
*> is a condition on the file, which no program sets up portably.
*> A compiler that refuses the phrase for a file on one mass storage volume, reads forwards or gives the current record
*> again displays other lines.
*> The later texts have the same rule: §2014:14.9.29.3 GR18, §2023:14.9.30.4 GR20.
IDENTIFICATION DIVISION.
PROGRAM-ID. PREVMS.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT RELF ASSIGN TO "PREVMS.DAT" ORGANIZATION IS RELATIVE
        ACCESS MODE IS DYNAMIC RELATIVE KEY IS K FILE STATUS IS ST.
DATA DIVISION.
FILE SECTION.
FD RELF.
01 R PIC X(5).
WORKING-STORAGE SECTION.
01 K PIC 9(4).
01 ST PIC XX.
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT RELF
    MOVE 1 TO K MOVE "AAAAA" TO R WRITE R END-WRITE
    MOVE 2 TO K MOVE "BBBBB" TO R WRITE R END-WRITE
    MOVE 3 TO K MOVE "CCCCC" TO R WRITE R END-WRITE
    CLOSE RELF
    OPEN INPUT RELF
    MOVE 3 TO K
    READ RELF END-READ
    DISPLAY "RANDOM   " ST " " R
    READ RELF PREVIOUS RECORD END-READ
    DISPLAY "PREVIOUS " ST " " R
    READ RELF PREVIOUS RECORD END-READ
    DISPLAY "PREVIOUS " ST " " R
    READ RELF PREVIOUS RECORD AT END DISPLAY "AT END   " ST END-READ
    CLOSE RELF
    STOP RUN.
