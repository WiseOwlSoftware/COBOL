*>--- conformance-case
*> id: merge_ends_at_a_write_that_is_not_successful
*> rules: [2002-GR-14.8.23.3-12, 2014-GR-14.9.23.3-12, GR-14.9.24.4-12]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:14.9.24.4 GR12 b): "If an exception condition exists as a result
*> of this implicit WRITE statement and there is an applicable USE
*> procedure that completes normally, the MERGE continues execution,
*> otherwise the MERGE statement is terminated." The rule is
*> §2014:14.9.23.3 GR12 and §2002:14.8.23.3 GR12.
*> Both input files have a record of the key 2, and OU is indexed by that
*> key, so the WRITE of the second one is not successful: the invalid key
*> condition, which is not fatal. There is no USE procedure. So the MERGE
*> is terminated there, and the records of the keys 3 and 4 are not
*> written. The program of the MERGE has the INITIAL attribute, so its
*> files are closed when it returns (the implicit CANCEL of the GOBACK
*> statement). A MERGE that continues writes 3TWO and 4ONE too.
*> The checking of EC-I-O is on, so the I-O status 22 is an exception
*> condition (§2023:14.6.13.1.1: without it "there is no link between
*> EC-I-O exception conditions and I-O status values").
>>TURN EC-I-O CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. MRGTERM.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT BACK-F ASSIGN TO "mrgterm3.dat" ORGANIZATION IS INDEXED
        ACCESS MODE IS SEQUENTIAL RECORD KEY IS BACK-K.
DATA DIVISION.
FILE SECTION.
FD  BACK-F.
01  BACK-R.
    05  BACK-K PIC X.
    05  PIC X(3).
WORKING-STORAGE SECTION.
01  E PIC X VALUE "N".
PROCEDURE DIVISION.
MAIN-P.
    CALL "MRGTERMI"
    OPEN INPUT BACK-F
    PERFORM UNTIL E = "Y"
        READ BACK-F NEXT RECORD
            AT END MOVE "Y" TO E
            NOT AT END DISPLAY BACK-R
        END-READ
    END-PERFORM
    CLOSE BACK-F
    DISPLAY "NO MORE RECORDS"
    STOP RUN.
END PROGRAM MRGTERM.
IDENTIFICATION DIVISION.
PROGRAM-ID. MRGTERMI IS INITIAL.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT I1 ASSIGN TO "mrgterm1.dat".
    SELECT I2 ASSIGN TO "mrgterm2.dat".
    SELECT OU ASSIGN TO "mrgterm3.dat" ORGANIZATION IS INDEXED
        ACCESS MODE IS SEQUENTIAL RECORD KEY IS OU-K.
    SELECT SW ASSIGN TO "mrgterm.tmp".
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
PROCEDURE DIVISION.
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
    GOBACK.
END PROGRAM MRGTERMI.
