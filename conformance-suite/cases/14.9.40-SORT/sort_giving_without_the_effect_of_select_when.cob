*>--- conformance-case
*> id: sort_giving_without_the_effect_of_select_when
*> rules: [GR-13.18.51.4-2, 2014-GR-13.18.51.3-2, GR-14.9.40.4-15,
*>    2014-GR-14.9.36.3-15]
*> accept: {from: 2014}
*> requires: [A.3-27, A.4.8]
*> source-format: free
*>---
*> §2023:14.9.40.4 GR15 b): "Each record is written as if a WRITE statement
*> without any optional phrases had been executed." §2023:13.18.51.4 GR2:
*> the SELECT WHEN clauses "have no effect for statements other than READ
*> statements, REWRITE statements with the FILE phrase, and WRITE
*> statements with the FILE phrase". The rules are §2014:14.9.36.3 GR15 and
*> §2014:13.18.51.3 GR2.
*> In both files a record has the key Z, for which no condition is true: a
*> WRITE statement with the FILE phrase of it, and at COBOL 2002 each WRITE
*> statement, has the status 45. File ONE has one record description and
*> file TWO has two. A compiler that evaluates the conditions for the
*> implicit WRITE statements runs the USE procedure with 45 and does not
*> write the record. The records are read back by files without the
*> clauses.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRTSELW.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    ALPHABET STD IS STANDARD-1.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT ONE ASSIGN TO "srtselw1.dat" ORGANIZATION SEQUENTIAL FILE STATUS SONE.
    SELECT TWO ASSIGN TO "srtselw2.dat" ORGANIZATION SEQUENTIAL FILE STATUS STWO.
    SELECT RONE ASSIGN TO "srtselw1.dat" ORGANIZATION SEQUENTIAL.
    SELECT RTWO ASSIGN TO "srtselw2.dat" ORGANIZATION SEQUENTIAL.
    SELECT S ASSIGN TO "srtselw.tmp".
DATA DIVISION.
FILE SECTION.
FD  ONE CODE-SET IS STD.
01  ONE-REC SELECT WHEN ONE-A.
    05  PIC X.
        88  ONE-A VALUE "A".
    05  PIC X(3).
FD  TWO CODE-SET IS STD.
01  TWO-REC-1 SELECT WHEN TWO-A.
    05  PIC X.
        88  TWO-A VALUE "A".
    05  PIC X(3).
01  TWO-REC-2 SELECT WHEN TWO-B.
    05  PIC X.
        88  TWO-B VALUE "B".
    05  PIC X(3).
FD  RONE CODE-SET IS STD.
01  RONE-REC PIC X(4).
FD  RTWO CODE-SET IS STD.
01  RTWO-REC PIC X(4).
SD  S.
01  S-REC.
    05  PIC X(3).
    05  S-KEY PIC 9.
WORKING-STORAGE SECTION.
01  SONE PIC XX.
01  STWO PIC XX.
01  E PIC X.
PROCEDURE DIVISION.
DECLARATIVES.
ERR-S SECTION.
    USE AFTER STANDARD EXCEPTION PROCEDURE ON ONE TWO.
ERR-P.
    DISPLAY "UNSUCCESSFUL " SONE " " STWO.
END DECLARATIVES.
MAIN-S SECTION.
MAIN-P.
    SORT S ON ASCENDING KEY S-KEY INPUT PROCEDURE IS FEED-S GIVING ONE TWO
    DISPLAY "ONE STATUS " SONE
    DISPLAY "TWO STATUS " STWO
    PERFORM SHOW-ONE
    PERFORM SHOW-TWO
    STOP RUN.
SHOW-ONE.
    OPEN INPUT RONE
    MOVE "N" TO E
    PERFORM UNTIL E = "Y"
        READ RONE
            AT END MOVE "Y" TO E
            NOT AT END DISPLAY "ONE " RONE-REC
        END-READ
    END-PERFORM
    CLOSE RONE.
SHOW-TWO.
    OPEN INPUT RTWO
    MOVE "N" TO E
    PERFORM UNTIL E = "Y"
        READ RTWO
            AT END MOVE "Y" TO E
            NOT AT END DISPLAY "TWO " RTWO-REC
        END-READ
    END-PERFORM
    CLOSE RTWO.
FEED-S SECTION.
FEED-P.
    RELEASE S-REC FROM "Ztw2"
    RELEASE S-REC FROM "Aon1".
