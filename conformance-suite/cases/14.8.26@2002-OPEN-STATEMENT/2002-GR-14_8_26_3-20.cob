*>--- conformance-case
*> id: 2002-GR-14_8_26_3-20
*> rules: [2002-GR-14.8.26.3-20, 2002-GR-14.5.12.1.5-T14.28, 2014-SR-8.10-T1.50, 2014-GR-14.9.26.3-20,
*>    GR-14.9.27.4-21, 2014-GR-14.6.12.1.5-T14.38, GR-14.6.13.1.6-T13.52, GR-14.9.27.4-22, GR-14.9.27.4-25]
*> accept: {from: 2002}
*> requires: [A.4.7, A.4.12]
*> source-format: free
*>---
*> §2002:14.8.26.3 GR20: "The SHARING phrase is effective only for files that are shareable." Table 14 of
*> §2002:14.5.12.1.5 gives EC-I-O-FILE-SHARING the category NF and the I-O status 6x. The file is opened through two
*> file connectors that share it with all others. Then the first OPEN statement has SHARING WITH NO OTHER, which
*> overrides the clause of the file control entry (§2002:9.1.14), and the second connector is refused: its status is 61,
*> the exception condition EC-I-O-FILE-SHARING exists and the USE procedure for that condition runs. After the CLOSE
*> statement the second connector opens the file.
*> A compiler that ignores the phrase of the OPEN statement displays no SHARING EXCEPTION line. One that raises another
*> condition does not enter the procedure. One that refuses every second connector displays 61 on the first line.
*> The later texts have the same rule: §2014:14.9.26.3 GR20, §2023:14.9.27.4 GR21, §2014:14.6.12.1.5 Table 14 row 38,
*> §2023:14.6.13.1.6 Table 13 row 52.
>>TURN EC-I-O-FILE-SHARING CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. SHAREX.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F1 ASSIGN TO "SHAREX.DAT" ORGANIZATION IS SEQUENTIAL
        SHARING WITH ALL OTHER LOCK MODE IS MANUAL FILE STATUS IS S1.
    SELECT F2 ASSIGN TO "SHAREX.DAT" ORGANIZATION IS SEQUENTIAL
        SHARING WITH ALL OTHER LOCK MODE IS MANUAL FILE STATUS IS S2.
DATA DIVISION.
FILE SECTION.
FD F1.
01 R1 PIC X(5).
FD F2.
01 R2 PIC X(5).
WORKING-STORAGE SECTION.
01 S1 PIC XX.
01 S2 PIC XX.
PROCEDURE DIVISION.
DECLARATIVES.
SH SECTION.
    USE AFTER EXCEPTION CONDITION EC-I-O-FILE-SHARING.
SH-P.
    DISPLAY "SHARING EXCEPTION " S2
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN-S SECTION.
MAIN-P.
    OPEN OUTPUT F1
    MOVE "FIRST" TO R1
    WRITE R1
    CLOSE F1
    OPEN INPUT F1
    OPEN INPUT F2
    DISPLAY "ALL OTHER " S1 " " S2
    CLOSE F2
    CLOSE F1
    OPEN INPUT SHARING WITH NO OTHER F1
    OPEN INPUT F2
    CLOSE F1
    OPEN INPUT F2
    DISPLAY "AFTER CLOSE " S2
    CLOSE F2
    STOP RUN.
