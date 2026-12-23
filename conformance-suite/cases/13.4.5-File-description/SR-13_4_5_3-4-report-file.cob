*>--- conformance-case
*> id: SR-13_4_5_3-4-report-file
*> rules: [SR-13.4.5.3-4]
*> source-format: free
*>---
*> §2023:13.4.5.3 SR4 stands under FORMATS 1 AND 3, so it holds for a line sequential report file: "neither the BLOCK CONTAINS clause nor
*> the RECORD CONTAINS clause shall be specified." The RECORD CONTAINS clause. Refused; a compiler that screens format 1 alone fails.
IDENTIFICATION DIVISION.
PROGRAM-ID. FXC19.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT C ASSIGN TO "lsrpt.txt" LINE SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD C REPORT RP RECORD CONTAINS 80 CHARACTERS.
REPORT SECTION.
RD RP.
1 DL TYPE DE.
   05 LINE PLUS 1 COLUMN 1 VALUE "k".
PROCEDURE DIVISION.
    STOP RUN.
