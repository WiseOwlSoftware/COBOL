*>--- conformance-case
*> id: pb8221-report-value-from-to-subscript
*> rules: [2002-FMT-13.13.1, 2014-FMT-13.15.1, FMT-13.15.2, 2002-FMT-13.16.61.1, 2014-FMT-13.18.63.1, FMT-13.18.63.2]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB8221. The table format with its TO phrase in an entry with an OCCURS clause. A report group description entry has the
*> report-section format of the VALUE clause, { VALUE IS | VALUES ARE } { literal-1 } … and nothing more (§2002:13.13.1 and
*> §2002:13.16.61.1 Format 4, §2014:13.15.1 and §2014:13.18.63.1 Format 4, §2023:13.15.2 and §2023:13.18.63.2 Format 4). The table
*> format, with its FROM phrase, is no format of this entry; each repetition takes its value from the list of literals by position
*> (§2002:13.16.61.3 GR19, §2014:13.18.63.3 GR20, §2023:13.18.63.4 GR23). The legal clause is pb8221_report_value_literals.
IDENTIFICATION DIVISION.
PROGRAM-ID. P8221H.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT PRT-F ASSIGN TO "P8221H.TXT"
        ORGANIZATION IS SEQUENTIAL.
    SELECT IN-F ASSIGN TO "P8221H.TXT"
        ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD  PRT-F
    RECORD CONTAINS 20 CHARACTERS
    REPORT IS RPT-1.
FD  IN-F
    RECORD CONTAINS 20 CHARACTERS.
01  IN-R PIC X(20).
WORKING-STORAGE SECTION.
01  EOF PIC X VALUE "N".
REPORT SECTION.
RD  RPT-1.
01  DET-L TYPE IS DETAIL LINE NUMBER IS PLUS 1.
    02  COLUMN NUMBER IS 1 PIC X OCCURS 2 TIMES STEP 2
        VALUE IS "A" FROM (1) TO (2).
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT PRT-F
    INITIATE RPT-1
    GENERATE DET-L
    TERMINATE RPT-1
    CLOSE PRT-F
    OPEN INPUT IN-F
    READ IN-F AT END MOVE "Y" TO EOF END-READ
    CLOSE IN-F
    IF EOF = "Y" DISPLAY "NO LINE" ELSE DISPLAY IN-R(1:9) END-IF
    STOP RUN.
