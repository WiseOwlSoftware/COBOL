*>--- conformance-case
*> id: merge_continues_after_a_write_that_is_not_successful
*> rules: [2002-GR-14.8.23.3-12, 2014-GR-14.9.23.3-12, GR-14.9.24.4-12, 2002-GR-14.8.47.3-34, 2014-GR-14.9.47.3-35, GR-14.9.51.4-38, 2014-GR-14.9.47.3-38,
*>    GR-14.9.51.4-42]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:14.9.24.4 GR12 b): "If an exception condition exists as a result
*> of this implicit WRITE statement and there is an applicable USE
*> procedure that completes normally, the MERGE continues execution,
*> otherwise the MERGE statement is terminated." The rule is
*> §2014:14.9.23.3 GR12 and §2002:14.8.23.3 GR12.
*> Both input files have a record of the key 2, and OU is indexed by that
*> key. The second of the two records is not written: the invalid key
*> condition exists, with the status 21 or 22 (§2023:9.1.13.4), and the USE
*> procedure completes normally. A MERGE that is terminated there has no
*> record of the keys 3 and 4 in OU, one that writes the record all the
*> same shows five records, and one that runs no USE procedure shows no
*> line of it.
IDENTIFICATION DIVISION.
PROGRAM-ID. MRGDUPK.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT I1 ASSIGN TO "mrgdupk1.dat".
    SELECT I2 ASSIGN TO "mrgdupk2.dat".
    SELECT OU ASSIGN TO "mrgdupk3.dat" ORGANIZATION IS INDEXED
        ACCESS MODE IS SEQUENTIAL RECORD KEY IS OU-K FILE STATUS IS SOU.
    SELECT SW ASSIGN TO "mrgdupk.tmp".
DATA DIVISION.
FILE SECTION.
FD  I1.
01  I1-R PIC X(4).
FD  I2.
01  I2-R PIC X(4).
FD  OU.
01  OU-R.
    05  OU-K PIC X.
    05  PIC X(3).
SD  SW.
01  SW-R.
    05  SW-K PIC 9.
    05  PIC X(3).
WORKING-STORAGE SECTION.
01  SOU PIC XX.
01  E PIC X VALUE "N".
PROCEDURE DIVISION.
DECLARATIVES.
U-S SECTION.
    USE AFTER STANDARD EXCEPTION PROCEDURE ON OU.
U-P.
    IF SOU = "21" OR "22" DISPLAY "KEY REFUSED" ELSE DISPLAY "OTHER STATUS " SOU END-IF.
END DECLARATIVES.
MAIN-S SECTION.
MAIN-P.
    OPEN OUTPUT I1 I2
    MOVE "1ONE" TO I1-R
    WRITE I1-R
    MOVE "2TWO" TO I1-R
    WRITE I1-R
    MOVE "4ONE" TO I1-R
    WRITE I1-R
    MOVE "2DUP" TO I2-R
    WRITE I2-R
    MOVE "3TWO" TO I2-R
    WRITE I2-R
    CLOSE I1 I2
    MERGE SW ON ASCENDING KEY SW-K USING I1 I2 GIVING OU
    DISPLAY "AFTER THE MERGE"
    OPEN INPUT OU
    PERFORM UNTIL E = "Y"
        READ OU NEXT RECORD
            AT END MOVE "Y" TO E
            NOT AT END DISPLAY OU-R
        END-READ
    END-PERFORM
    CLOSE OU
    STOP RUN.
