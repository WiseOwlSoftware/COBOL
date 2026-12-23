*>--- conformance-case
*> id: pb8211_index_offset_constant
*> rules: [SR-13.10.3-2, 2002-SR-13.9.2-2, 2014-SR-13.10.2-2, FMT-8.4.2.3.2, 2002-FMT-8.4.1.2.1]
*> accept: {from: 2002}
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB8211. "constant-name-1 may be used anywhere that a format specifies a literal of the class and category of
*> constant-name-1" (§2002:13.9.2 SR2, §2014:13.10.2 SR2, §2023:13.10.3 SR2), and an integer-n of a format is an integer literal
*> (§2002:5.4, §2014:5.5, §2023:5.5).
*> The subscript format prints index-name-1 followed by + or - and integer-1 (§2002:8.4.1.2.1, §2014:8.4.1.2.1, §2023:8.4.2.3.2).
*> With I at 3 and the constant 2, occurrences 5 and 1 are changed. Why it can fail: the index-name is refused as an operand of an
*> arithmetic expression, since what follows the sign is a word.
IDENTIFICATION DIVISION.
PROGRAM-ID. P8211I.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 STEP-1 CONSTANT AS 2.
01 T.
   05 E PIC 9 OCCURS 5 INDEXED BY I VALUE 1.
PROCEDURE DIVISION.
MAIN.
    SET I TO 3.
    MOVE 7 TO E(I + STEP-1).
    MOVE 8 TO E(I - STEP-1).
    DISPLAY T.
    STOP RUN.
