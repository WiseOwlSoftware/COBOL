*>--- conformance-case
*> id: 2014-GR-7_3_11_3-1-terminate-varying_control
*> rules: [GR-7.3.14.4-5, 2014-GR-7.3.11.3-5]
*> accept: {from: 2014}
*> requires: [A.4.11]
*> source-format: free
*>---
*> §2023:7.3.14.4 GR5: "If the FLAG-02 directive is not specified, the
*> default for all options is off." The control of
*> 2014-GR-7_3_11_3-1-terminate-varying: the same program without the
*> directive. That test fails when the marked line is flagged here too.
*> Fails if the program is not accepted or prints another line.
IDENTIFICATION DIVISION.
PROGRAM-ID. FLGOPT4C.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT RPTF ASSIGN TO "flgoptf.rpt".
DATA DIVISION.
FILE SECTION.
FD RPTF REPORT IS R1.
WORKING-STORAGE SECTION.
01 R PIC X VALUE "5".
REPORT SECTION.
RD R1.
01 D1 TYPE DETAIL.
   05 LINE PLUS 1.
      10 COLUMN 1 PIC X VALUE "A" OCCURS 2 STEP 2 VARYING V1 FROM 1.
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT RPTF
    INITIATE R1
    GENERATE D1
    TERMINATE R1 *> <<
    CLOSE RPTF
    DISPLAY R
    STOP RUN.
