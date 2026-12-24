*>--- conformance-case
*> id: sort_merge_national_fill_2023
*> rules: [GR-14.9.24.4-13, GR-14.9.40.4-16]
*> accept: {from: 2023}
*> source-format: free
*> portable: unverified
*>---
*> §2023:14.9.24.4 GR13 a) and §2023:14.9.40.4 GR16 a): the file of the GIVING phrase holds fixed-length records longer than
*> file-name-1's, and its one record is a national data item or an elementary item of usage national and category numeric:
*> "the record is filled with national space characters."
*> OUTN's record is a national item of three characters, OUTD's a numeric item of usage national of three digits; the
*> records of the sort-merge file have two. GR16 names the record of file-name-2, the USING file, GR13 the one of the GIVING
*> file: every file of the test has a national record alone, so both readings give the national space.
*> OUTD is read back through a national record of three characters.
*> Fails if the third character is not a national space (alphanumeric spaces in its place are another character).
IDENTIFICATION DIVISION.
PROGRAM-ID. SMNATFILL23.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    ALPHABET NAT-SEQ FOR NATIONAL IS N"1234567890".
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT IN1 ASSIGN TO "smnf1.dat" ORGANIZATION IS SEQUENTIAL.
    SELECT IN2 ASSIGN TO "smnf2.dat" ORGANIZATION IS SEQUENTIAL.
    SELECT OUTN ASSIGN TO "smnfn.dat" ORGANIZATION IS SEQUENTIAL.
    SELECT OUTD ASSIGN TO "smnfd.dat" ORGANIZATION IS SEQUENTIAL.
    SELECT BACKD ASSIGN TO "smnfd.dat" ORGANIZATION IS SEQUENTIAL.
    SELECT SW ASSIGN TO "smnf.tmp".
DATA DIVISION.
FILE SECTION.
FD IN1.
01 IN1-REC PIC N(2).
FD IN2.
01 IN2-REC PIC N(2).
FD OUTN.
01 OUTN-REC PIC N(3).
FD OUTD.
01 OUTD-REC PIC 9(3) USAGE NATIONAL.
FD BACKD.
01 BACKD-REC PIC N(3).
SD SW.
01 SW-REC PIC N(2).
WORKING-STORAGE SECTION.
01 VERB PIC X(5).
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT IN1 IN2
    MOVE N"12" TO IN1-REC WRITE IN1-REC
    MOVE N"34" TO IN2-REC WRITE IN2-REC
    CLOSE IN1 IN2
    MOVE "MERGE" TO VERB
    MERGE SW ON ASCENDING KEY SW-REC
        COLLATING SEQUENCE FOR NATIONAL IS NAT-SEQ
        USING IN1 IN2 GIVING OUTN OUTD
    PERFORM SHOW-FILES
    MOVE "SORT" TO VERB
    SORT SW ON ASCENDING KEY SW-REC
        COLLATING SEQUENCE FOR NATIONAL IS NAT-SEQ
        USING IN1 IN2 GIVING OUTN OUTD
    PERFORM SHOW-FILES
    STOP RUN.
SHOW-FILES.
    OPEN INPUT OUTN BACKD
    READ OUTN AT END DISPLAY VERB " NO RECORD" END-READ
    IF OUTN-REC (1:2) = N"12" AND OUTN-REC (3:1) = N" "
        DISPLAY VERB " NATIONAL ITEM: NATIONAL SPACE"
    ELSE
        DISPLAY VERB " NATIONAL ITEM: ANOTHER FILL"
    END-IF
    READ BACKD AT END DISPLAY VERB " NO RECORD" END-READ
    IF BACKD-REC (1:2) = N"12" AND BACKD-REC (3:1) = N" "
        DISPLAY VERB " NUMERIC ITEM: NATIONAL SPACE"
    ELSE
        DISPLAY VERB " NUMERIC ITEM: ANOTHER FILL"
    END-IF
    CLOSE OUTN BACKD.
