*>--- conformance-case
*> id: pb9763_report_source_names_own_item_beside_container_global_constant
*> rules: [GR-8.4.6.2.1-3, 2014-GR-8.4.5.1-3, 2002-GR-8.4.5.1-3]
*> accept: {from: 2002}
*> output-file: {name: PB9763RP.TXT, expected: pb9763_report_source.txt}
*> requires: [A.1-159, A.4.11]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB9763 - §2023:8.4.6.2.1 GR3 a) (§2014:8.4.5.1 GR3 a), §2002:8.4.5.1 GR3 a)): "If the name is declared in source element B, the item in
*> source element B is the referenced item."
*> PB9763RO declares the GLOBAL constants KN = 5 and KS = "O"; PB9763RI declares the items KN with the value 3 and KS
*> with the value "loc". Each is the item its SOURCE clause names, so the detail line is 03 at column 1 and loc at column 5. Taken for
*> the constant, KN prints 05 and KS prints O or is refused.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9763RO.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 KN CONSTANT IS GLOBAL AS 5.
01 KS CONSTANT IS GLOBAL AS "O".
PROCEDURE DIVISION.
    CALL "PB9763RI"
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9763RI.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "PB9763RP.TXT".
DATA DIVISION.
FILE SECTION.
FD F REPORT IS R.
WORKING-STORAGE SECTION.
01 KN PIC 99 VALUE 3.
01 KS PIC X(3) VALUE "loc".
REPORT SECTION.
RD R.
01 D TYPE DETAIL LINE PLUS 1.
   02 COLUMN 1 PIC 99 SOURCE KN.
   02 COLUMN 5 PIC X(3) SOURCE KS.
PROCEDURE DIVISION.
    OPEN OUTPUT F
    INITIATE R
    GENERATE D
    TERMINATE R
    CLOSE F
    DISPLAY "END"
    EXIT PROGRAM.
END PROGRAM PB9763RI.
END PROGRAM PB9763RO.
