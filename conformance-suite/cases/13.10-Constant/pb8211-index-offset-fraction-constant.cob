*>--- conformance-case
*> id: pb8211-index-offset-fraction-constant
*> rules: [SR-13.10.3-2, 2002-SR-13.9.2-2, 2014-SR-13.10.2-2, FMT-8.4.2.3.2, 2002-FMT-8.4.1.2.1]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB8211. integer-1 after the sign of an index-name subscript is unsigned and an integer (§2002:5.4, §2014:5.5,
*> §2023:5.5), so the constant-name of 1.5 stands for no literal the format prints there. Why it can fail: every numeric
*> constant-name is taken for integer-1.
IDENTIFICATION DIVISION.
PROGRAM-ID. P8211I.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 STEP-1 CONSTANT AS 1.5.
01 T.
   05 E PIC 9 OCCURS 5 INDEXED BY I VALUE 1.
PROCEDURE DIVISION.
MAIN.
    SET I TO 3.
    MOVE 7 TO E(I + STEP-1).
    MOVE 8 TO E(I - STEP-1).
    DISPLAY T.
    STOP RUN.
