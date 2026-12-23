*>--- conformance-case
*> id: pb8077-literals-of-two-classes
*> rules: [SR-13.15.3-14, 2002-SR-13.13.2-14, 2014-SR-13.15.2-14]
*> source-format: free
*>---
*> §2023:13.15.3 SR14 (§2002:13.13.2 SR14, §2014:13.15.2 SR14) implies PICTURE X for an alphanumeric literal and PICTURE N for a
*> national one: "A PICTURE clause is implied", one for the entry, so literals of two classes imply none and the entry lacks its PICTURE
*> clause (the determination D-IMPLIED-PICTURE, docs/conformance 3). Refused.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8077TC.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT R ASSIGN TO "PB8077TC.TXT".
DATA DIVISION.
FILE SECTION.
FD R REPORT IS RP.
REPORT SECTION.
RD RP.
01 DL TYPE DETAIL.
   05 LINE PLUS 1.
      10 COLUMNS ARE 1, 6, 11 VALUES ARE "THIS" N"DAY" "NEXT".
PROCEDURE DIVISION.
    OPEN OUTPUT R INITIATE RP GENERATE DL TERMINATE RP CLOSE R
    STOP RUN.
