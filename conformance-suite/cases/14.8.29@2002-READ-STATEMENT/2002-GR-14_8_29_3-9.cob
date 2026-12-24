*>--- conformance-case
*> id: 2002-GR-14_8_29_3-9
*> rules: [2002-GR-14.8.29.3-9, 2014-GR-14.9.29.3-10]
*> accept: [2002, 2014]
*> requires: [A.3-32, A.4.7]
*> source-format: free
*> portable: unverified
*>---
*> §2002:14.8.29.3 GR9a: "The file position indicator is unchanged". §2002:14.8.29.3 GR9b: "A value is placed into the
*> I-O status associated with file-name-1 to indicate the record operation conflict condition". §2002:14.8.29.3 GR9d:
*> "The key of reference for indexed files is unchanged". F2 reads by the alternate record key; F1 locks the next record
*> in that sequence. §2002:9.1.12.7 GR1: "The input-output statement is unsuccessful due to an attempt to access a
*> record that is currently locked by another file connector". The READ NEXT statement of F2 has status 51 twice. After
*> F1 has released the lock the same statement gives that record, B2, and then A3, which follows it by the alternate
*> key.
*> A compiler that moves the file position indicator at the unsuccessful READ statement displays A3 on the fourth line.
*> One that goes back to the prime record key displays another record. One that ignores the lock displays 00 on the
*> second line. BLOCK CONTAINS 1 RECORDS keeps the records in physical blocks of their own (§2002:9.1.15).
*> The text of 2014 has the same rule: §2014:14.9.29.3 GR10. The text of 2023 also sets status 46 for a sequential READ
*> after an unsuccessful one (§2023:14.9.30.4 GR21), so what it requires here is a determination: DETERMINATION READ-STATUS-46.
IDENTIFICATION DIVISION.
PROGRAM-ID. LKCONF.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    ALPHABET STD IS STANDARD-1.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F1 ASSIGN TO "LKCONF.DAT" ORGANIZATION IS INDEXED
        ACCESS MODE IS DYNAMIC RECORD KEY IS A1 ALTERNATE RECORD KEY IS B1
        COLLATING SEQUENCE IS STD
        SHARING WITH ALL OTHER LOCK MODE IS MANUAL FILE STATUS IS S1.
    SELECT F2 ASSIGN TO "LKCONF.DAT" ORGANIZATION IS INDEXED
        ACCESS MODE IS DYNAMIC RECORD KEY IS A2 ALTERNATE RECORD KEY IS B2
        COLLATING SEQUENCE IS STD
        SHARING WITH ALL OTHER LOCK MODE IS MANUAL FILE STATUS IS S2.
DATA DIVISION.
FILE SECTION.
FD F1 BLOCK CONTAINS 1 RECORDS.
01 R1.
   05 A1 PIC X.
   05 B1 PIC X.
FD F2 BLOCK CONTAINS 1 RECORDS.
01 R2.
   05 A2 PIC X.
   05 B2 PIC X.
WORKING-STORAGE SECTION.
01 S1 PIC XX.
01 S2 PIC XX.
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT F1
    MOVE "A3" TO R1 WRITE R1 END-WRITE
    MOVE "B2" TO R1 WRITE R1 END-WRITE
    MOVE "C1" TO R1 WRITE R1 END-WRITE
    CLOSE F1
    OPEN I-O F1
    OPEN I-O F2
    MOVE "1" TO B2
    START F2 KEY IS EQUAL TO B2 END-START
    READ F2 NEXT RECORD END-READ
    DISPLAY "FIRST  " S2 " " R2
    MOVE "B" TO A1
    READ F1 WITH LOCK END-READ
    READ F2 NEXT RECORD END-READ
    DISPLAY "SECOND " S2
    READ F2 NEXT RECORD END-READ
    DISPLAY "SECOND " S2
    UNLOCK F1 RECORDS
    READ F2 NEXT RECORD END-READ
    DISPLAY "SECOND " S2 " " R2
    READ F2 NEXT RECORD END-READ
    DISPLAY "THIRD  " S2 " " R2
    CLOSE F1
    CLOSE F2
    STOP RUN.
