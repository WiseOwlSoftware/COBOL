*>--- conformance-case
*> id: pb9018_code_identifier_evaluated_once_for_each_group
*> rules: [2002-GR-13.16.12.3-3, 2014-GR-13.18.12.3-3, GR-13.18.12.4-3]
*> accept: {from: 2002}
*> requires: [A.4.11]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB9018. §2002:13.16.12.3 GR3 (§2014:13.18.12.3 GR3, §2023:13.18.12.4 GR3): "If identifier-1 is specified, it is
*> evaluated at the start of the processing for each body group, either during page advance processing, as detailed in the
*> GENERATE statement, or whenever page advance processing is not performed." The report has one detail, no page limit and
*> no heading, so each GENERATE processes one body group and no page advance: the function that is identifier-1 is
*> activated once for each GENERATE, and not by INITIATE or TERMINATE. A compiler that evaluates it once for each report
*> line, or twice for the first group, displays more lines.
IDENTIFICATION DIVISION.
FUNCTION-ID. CODEF.
DATA DIVISION.
LINKAGE SECTION.
01 R PIC XX.
PROCEDURE DIVISION RETURNING R.
    DISPLAY "CODE EVALUATED"
    MOVE "Q1" TO R
    GOBACK.
END FUNCTION CODEF.
IDENTIFICATION DIVISION.
PROGRAM-ID. CODEEV.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    FUNCTION CODEF.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT RPT-FILE ASSIGN TO "CODEEV.TXT".
DATA DIVISION.
FILE SECTION.
FD RPT-FILE REPORT IS RPT.
REPORT SECTION.
RD RPT CODE IS FUNCTION CODEF.
01 DET TYPE DETAIL.
   05 LINE PLUS 1.
      10 COLUMN 1 PIC X(3) VALUE "ONE".
   05 LINE PLUS 1.
      10 COLUMN 1 PIC X(3) VALUE "TWO".
PROCEDURE DIVISION.
    OPEN OUTPUT RPT-FILE
    DISPLAY "INITIATE"
    INITIATE RPT
    DISPLAY "GENERATE 1"
    GENERATE DET
    DISPLAY "GENERATE 2"
    GENERATE DET
    DISPLAY "TERMINATE"
    TERMINATE RPT
    CLOSE RPT-FILE
    STOP RUN.
END PROGRAM CODEEV.
