*>--- conformance-case
*> id: report_varying_by_noninteger
*> rules: [GR-13.18.64.4-5, 2014-GR-13.18.64.3-5, 2002-GR-13.16.62.3-5,
*>    2002-GR-14.5.12.1.5-T14.91, 2014-GR-14.6.12.1.5-T14.102,
*>    GR-14.6.13.1.6-T13.127, 2014-GR-13.18.64.3-6]
*> accept: {from: 2002}
*> requires: [A.3-46, A.4.11, A.4.12]
*> source-format: free
*>---
*> §2023:13.18.64.4 GR5: "If the evaluation of arithmetic-expression-1 or
*> arithmetic-expression-2 produces a noninteger value and the VARYING
*> clause was specified in a report description entry, the
*> EC-REPORT-VARYING exception condition is set to exist". The rule is GR5
*> of §2014:13.18.64.3 and §2002:13.16.62.3.
*> D has BY W, and W is 2 for the first GENERATE and 1.5 for the second:
*> the condition exists for the second alone. E has FROM W + 1, which is
*> 2.5, and an integer BY. A compiler that rounds or truncates the value
*> continues without the condition.
>>TURN EC-REPORT-VARYING CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. VARYBY.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT PRT ASSIGN TO "varyby.txt".
DATA DIVISION.
FILE SECTION.
FD  PRT REPORT IS R.
WORKING-STORAGE SECTION.
01  W PIC 9V9 VALUE 2.
REPORT SECTION.
RD  R.
01  D TYPE DETAIL LINE PLUS 1.
    03  COLUMN 1 PIC 99 OCCURS 3 TIMES STEP 3 VARYING V FROM 1 BY W SOURCE V.
01  E TYPE DETAIL LINE PLUS 1.
    03  COLUMN 1 PIC 99 OCCURS 3 TIMES STEP 3 VARYING U FROM W + 1 BY 1 SOURCE U.
PROCEDURE DIVISION.
DECLARATIVES.
X-S SECTION.
    USE AFTER EXCEPTION CONDITION EC-REPORT-VARYING.
X-P.
    DISPLAY "EC-REPORT-VARYING"
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN-S SECTION.
MAIN-P.
    OPEN OUTPUT PRT
    INITIATE R
    DISPLAY "BY 2"
    GENERATE D
    MOVE 1.5 TO W
    DISPLAY "BY 1.5"
    GENERATE D
    DISPLAY "FROM 2.5"
    GENERATE E
    STOP RUN.
