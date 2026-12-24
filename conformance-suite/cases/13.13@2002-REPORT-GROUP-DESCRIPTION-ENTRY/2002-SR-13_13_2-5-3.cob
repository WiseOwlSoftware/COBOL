*>--- conformance-case
*> id: 2002-SR-13_13_2-5-3
*> rules: [2002-SR-13.13.2-5, 2014-SR-13.15.2-5, SR-13.15.3-5]
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.13.2 SR5: "The TYPE clause may be specified only in a level 1 entry and shall be specified in every level 1
*> entry." A refusal: the level 1 entry has its TYPE clause, and an entry at level 2 has one also. A compiler that
*> accepts it fails.
*> The later texts have the same rule: §2014:13.15.2 SR5, §2023:13.15.3 SR5.
IDENTIFICATION DIVISION.
PROGRAM-ID. RGTYPE2.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT RPT-FILE ASSIGN TO "RGTYPE2".
DATA DIVISION.
FILE SECTION.
FD  RPT-FILE REPORT IS R1.
REPORT SECTION.
RD  R1.
01  DTL TYPE DETAIL.
    02  LINE PLUS 1.
        03  COLUMN 1 PIC X(5) VALUE "HEAD1".
01  DTL2 TYPE DETAIL.
    02  LINE PLUS 1 TYPE DETAIL.
        03  COLUMN 1 PIC X(5) VALUE "HEAD2".
PROCEDURE DIVISION.
MAIN-PARA.
    OPEN OUTPUT RPT-FILE
    INITIATE R1
    GENERATE DTL
    TERMINATE R1
    CLOSE RPT-FILE
    DISPLAY "ACCEPTED"
    STOP RUN.
