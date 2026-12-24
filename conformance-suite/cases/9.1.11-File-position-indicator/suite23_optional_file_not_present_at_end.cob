*>--- conformance-case
*> id: suite23_optional_file_not_present_at_end
*> rules: [GR-9.1.11-2]
*> accept: {from: 2023}
*> source-format: free
*> portable: unverified
*>---
*> §2023:9.1.11: "The file position indicator contains the value of the current key ... or indicates one of the
*> following conditions for the file connector: ... An optional input file is not present."
*> The OPEN INPUT of an OPTIONAL file that is not there is successful with the status 05, and its first
*> sequential READ finds the indication: the at end condition with the status 10 (§2023:14.9.30.4 GR10). A
*> sequential, a relative and an indexed file are shown; the READ of a file that is there, and has no record,
*> shows 10 after an OPEN with 00.
*> Fails if the OPEN leaves no indication: the READ then sets another status (47, 46) or makes a record
*> available (RECORD).
IDENTIFICATION DIVISION.
PROGRAM-ID. S23OPTN.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT OPTIONAL SQ ASSIGN TO "S23OPTNS.DAT" ORGANIZATION IS SEQUENTIAL FILE STATUS IS ST.
    SELECT OPTIONAL RL ASSIGN TO "S23OPTNR.DAT" ORGANIZATION IS RELATIVE FILE STATUS IS ST.
    SELECT OPTIONAL IX ASSIGN TO "S23OPTNI.DAT" ORGANIZATION IS INDEXED RECORD KEY IS IX-KEY
        FILE STATUS IS ST.
    SELECT OPTIONAL EM ASSIGN TO "S23OPTNE.DAT" ORGANIZATION IS SEQUENTIAL FILE STATUS IS ST.
DATA DIVISION.
FILE SECTION.
FD SQ.
01 SQ-REC PIC X(3).
FD RL.
01 RL-REC PIC X(3).
FD IX.
01 IX-REC.
    05 IX-KEY PIC X(3).
FD EM.
01 EM-REC PIC X(3).
WORKING-STORAGE SECTION.
01 ST PIC XX VALUE "??".
PROCEDURE DIVISION.
MAIN-P.
    OPEN INPUT SQ
    DISPLAY "SEQUENTIAL OPEN " ST
    READ SQ AT END DISPLAY "SEQUENTIAL END  " ST NOT AT END DISPLAY "RECORD" END-READ
    CLOSE SQ
    OPEN INPUT RL
    DISPLAY "RELATIVE   OPEN " ST
    READ RL AT END DISPLAY "RELATIVE   END  " ST NOT AT END DISPLAY "RECORD" END-READ
    CLOSE RL
    OPEN INPUT IX
    DISPLAY "INDEXED    OPEN " ST
    READ IX AT END DISPLAY "INDEXED    END  " ST NOT AT END DISPLAY "RECORD" END-READ
    CLOSE IX
    OPEN OUTPUT EM
    CLOSE EM
    OPEN INPUT EM
    DISPLAY "PRESENT    OPEN " ST
    READ EM AT END DISPLAY "PRESENT    END  " ST NOT AT END DISPLAY "RECORD" END-READ
    CLOSE EM
    STOP RUN.
