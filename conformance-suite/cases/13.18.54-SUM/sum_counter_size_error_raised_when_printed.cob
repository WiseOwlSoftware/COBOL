*>--- conformance-case
*> id: sum_counter_size_error_raised_when_printed
*> rules: [2014-GR-13.18.54.3-4, GR-13.18.54.4-4]
*> accept: {from: 2014}
*> requires: [A.3-46, A.4.11, A.4.12]
*> source-format: free
*>---
*> §2023:13.18.54.4 GR4: "If the associated size error indicator is set, an
*> EC-REPORT-SUM-SIZE exception condition is set to exist and the printable
*> item is filled with spaces." The rule is §2014:13.18.54.3 GR4.
*> The counter has one digit and gets 8 twice: the second addition sets the
*> size error indicator. Checking is not in effect for the GENERATE
*> statements, and it is for the TERMINATE statement, which prints the
*> counter: the condition exists then. A compiler that raises it for the
*> addition alone prints no SUM SIZE.
IDENTIFICATION DIVISION.
PROGRAM-ID. SUMSIZ4.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT PRT ASSIGN TO "SUMSIZ4.TXT".
DATA DIVISION.
FILE SECTION.
FD  PRT REPORT IS R.
WORKING-STORAGE SECTION.
01  Q PIC 9.
REPORT SECTION.
RD  R CONTROL IS FINAL PAGE LIMIT IS 10 LINES.
01  D TYPE DETAIL LINE PLUS 1.
    03  COLUMN 1 PIC X VALUE "D".
01  F TYPE CONTROL FOOTING FINAL LINE PLUS 1.
    03  COLUMN 1 PIC 9 SUM Q.
PROCEDURE DIVISION.
DECLARATIVES.
SIZE-ERR SECTION.
    USE AFTER EXCEPTION CONDITION EC-REPORT-SUM-SIZE.
SIZE-ERR-P.
    DISPLAY "SUM SIZE"
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN SECTION.
MAIN-P.
    OPEN OUTPUT PRT
    INITIATE R
    MOVE 8 TO Q
    GENERATE D
    GENERATE D
    DISPLAY "TERMINATE"
>>TURN EC-REPORT-SUM-SIZE CHECKING ON
    TERMINATE R
>>TURN EC-REPORT-SUM-SIZE CHECKING OFF
    DISPLAY "END"
    STOP RUN.
