*>--- conformance-case
*> id: 2002-GR-13_16_12_3-2
*> rules: [2002-GR-13.16.12.3-2, 2014-GR-13.18.12.3-2, GR-13.18.12.4-2]
*> accept: {from: 2002}
*> requires: [A.4.11]
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.16.12.3 GR2: "The characters occupied by literal-1 or identifier-1 are not included in the descriptions of
*> the lines in the report, but are included in the logical record size." The page has ten columns and the CODE clause
*> gives two characters. §2002:13.16.14.3 GR5: "Any report line shall be defined in such a way that, when printed, the
*> final column position of the last printable item does not exceed the page width. If this rule is violated the
*> EC-REPORT-PAGE-WIDTH exception condition is set to exist". A line of ten columns fits, since the code is no part of
*> the line. A line of eleven columns does not fit.
*> A compiler that counts the characters of the code in the line raises the condition for the line of ten columns. That
*> the logical record holds the two characters is seen only on the storage medium.
*> The later texts have the same rule: §2014:13.18.12.3 GR2, §2023:13.18.12.4 GR2.
>>TURN EC-REPORT CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. CODEWID.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT RPT-FILE ASSIGN TO "CODEWID.TXT".
DATA DIVISION.
FILE SECTION.
FD RPT-FILE REPORT IS RPT.
WORKING-STORAGE SECTION.
01 X PIC X(11) VALUE "ABCDEFGHIJK".
01 E PIC X(30).
01 F PIC X VALUE "Y".
01 G PIC X VALUE "Y".
REPORT SECTION.
RD RPT CODE IS "ZZ" PAGE LIMITS ARE 60 LINES 10 COLUMNS.
01 D-FITS TYPE DETAIL LINE PLUS 1.
   05 COLUMN PLUS 1 PIC X(5) SOURCE X PRESENT WHEN F = "Y".
   05 COLUMN PLUS 1 PIC X(5) SOURCE X PRESENT WHEN G = "Y".
01 D-WIDE TYPE DETAIL LINE PLUS 1.
   05 COLUMN PLUS 1 PIC X(5) SOURCE X PRESENT WHEN F = "Y".
   05 COLUMN PLUS 1 PIC X(6) SOURCE X PRESENT WHEN G = "Y".
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT RPT-FILE
    INITIATE RPT
    SET LAST EXCEPTION TO OFF
    GENERATE D-FITS
    MOVE FUNCTION EXCEPTION-STATUS TO E
    DISPLAY "10 COLUMNS [" E "]"
    GENERATE D-WIDE
    MOVE FUNCTION EXCEPTION-STATUS TO E
    DISPLAY "11 COLUMNS [" E "]"
    TERMINATE RPT
    CLOSE RPT-FILE
    STOP RUN.
