*>--- conformance-case
*> id: 2002-GR-13_13_3-2
*> rules: [2002-GR-13.13.3-2, 2014-GR-13.15.3-2, GR-13.15.4-2]
*> accept: {from: 2002}
*> requires: [A.4.11]
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.13.3 GR2: "the USAGE, PICTURE, BLANK WHEN ZERO and JUSTIFIED clauses are the same clauses as those that are
*> described under the general format for a data description entry and shall obey the syntax rules and general rules
*> defined for each clause". The PICTURE clause gives a report item its size by the rules of data items: 9(4)V99 has six
*> character positions, because V is not counted, and ZZZ9.99 has seven. Each stands after an item of three columns in a
*> page of nine columns. §2002:13.16.14.3 GR5: "Any report line shall be defined in such a way that, when printed, the
*> final column position of the last printable item does not exceed the page width. If this rule is violated the
*> EC-REPORT-PAGE-WIDTH exception condition is set to exist".
*> A compiler that counts the V in the size of a report item raises the condition for the first line. One that does not
*> count the point does not raise it for the second. The USAGE and JUSTIFIED clauses are not used here. The PRESENT WHEN
*> clauses make the overflow a condition of the run and not of the text.
*> The later texts have the same rule: §2014:13.15.3 GR2, §2023:13.15.4 GR2.
>>TURN EC-REPORT CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. PICWID.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT RPT-FILE ASSIGN TO "PICWID.TXT".
DATA DIVISION.
FILE SECTION.
FD RPT-FILE REPORT IS RPT.
WORKING-STORAGE SECTION.
01 N PIC 9(4)V99 VALUE 1234.56.
01 E PIC X(30).
01 F PIC X VALUE "Y".
01 G PIC X VALUE "Y".
REPORT SECTION.
RD RPT PAGE LIMITS ARE 60 LINES 9 COLUMNS.
01 D-FITS TYPE DETAIL LINE PLUS 1.
   05 COLUMN PLUS 1 PIC X(3) VALUE "ABC" PRESENT WHEN F = "Y".
   05 COLUMN PLUS 1 PIC 9(4)V99 BLANK WHEN ZERO SOURCE N PRESENT WHEN G = "Y".
01 D-WIDE TYPE DETAIL LINE PLUS 1.
   05 COLUMN PLUS 1 PIC X(3) VALUE "ABC" PRESENT WHEN F = "Y".
   05 COLUMN PLUS 1 PIC ZZZ9.99 SOURCE N PRESENT WHEN G = "Y".
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT RPT-FILE
    INITIATE RPT
    SET LAST EXCEPTION TO OFF
    GENERATE D-FITS
    MOVE FUNCTION EXCEPTION-STATUS TO E
    DISPLAY "9(4)V99 [" E "]"
    GENERATE D-WIDE
    MOVE FUNCTION EXCEPTION-STATUS TO E
    DISPLAY "ZZZ9.99 [" E "]"
    TERMINATE RPT
    CLOSE RPT-FILE
    STOP RUN.
