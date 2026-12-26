*>--- conformance-case
*> id: pb9763_assign_word_and_report_code_beside_container_global_constants
*> rules: [GR-8.4.6.2.1-3, 2014-GR-8.4.5.1-3, 2002-GR-8.4.5.1-3]
*> accept: {from: 2002}
*> output-file: {name: PB9763AR.TXT, expected: pb9763_report_code.txt}
*> requires: [A.1-159, A.4.11]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB9763 - §2023:8.4.6.2.1 GR3 a) (§2014:8.4.5.1 GR3 a), §2002:8.4.5.1 GR3 a)): "If the name is declared in source element B, the item in
*> source element B is the referenced item."
*> PB9763AO declares the GLOBAL constants KA = "PB9763AO.DAT" and KK = "O".
*>   ASSIGN TO KA: PB9763AI declares KA itself, so the word names no constant and is a device-name (docs/conformance, the ASSIGN
*>      clause): the file PB9763AO.DAT is never made, and OPEN INPUT of it gives the I-O status 35.
*>   CODE IS KK: identifier-1 is PB9763AI's item KK, "I" (§2023:13.18.12.4 GR3), and starts each line of the report file: I, then the
*>      detail. The constant gives Odet.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9763AO.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 KA CONSTANT IS GLOBAL AS "PB9763AO.DAT".
01 KK CONSTANT IS GLOBAL AS "O".
PROCEDURE DIVISION.
    CALL "PB9763AI"
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9763AI.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO KA.
    SELECT C ASSIGN TO "PB9763AO.DAT" FILE STATUS IS ST.
    SELECT P ASSIGN TO "PB9763AR.TXT".
DATA DIVISION.
FILE SECTION.
FD F.
01 FR PIC X(3).
FD C.
01 CR PIC X(3).
FD P REPORT IS R.
WORKING-STORAGE SECTION.
01 KA PIC X VALUE "I".
01 KK PIC X VALUE "I".
01 ST PIC XX.
REPORT SECTION.
RD R CODE IS KK.
01 D TYPE DETAIL LINE PLUS 1.
   02 COLUMN 1 PIC X(3) VALUE "det".
PROCEDURE DIVISION.
    OPEN OUTPUT F
    WRITE FR FROM "a"
    CLOSE F
    OPEN INPUT C
    DISPLAY ST
    OPEN OUTPUT P
    INITIATE R
    GENERATE D
    TERMINATE R
    CLOSE P
    EXIT PROGRAM.
END PROGRAM PB9763AI.
END PROGRAM PB9763AO.
