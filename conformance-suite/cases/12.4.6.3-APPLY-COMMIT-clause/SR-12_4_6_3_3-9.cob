*>--- conformance-case
*> id: SR-12_4_6_3_3-9
*> rules: [SR-12.4.6.3.3-9]
*> accept: {from: 2023}
*> requires: [A.3-6, A.4.3, A.4.11]
*> source-format: free
*> portable: unverified
*>---
*> §2023:12.4.6.3.3 SR9: the file status items and the items "specified in the linage or record clauses of those file
*> descriptions are automatically subject to the APPLY COMMIT clause". Each is changed after the COMMIT and has
*> its value of the COMMIT after the ROLLBACK.
IDENTIFICATION DIVISION.
PROGRAM-ID. FXC13.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "a12.dat" FILE STATUS IS FS.
    SELECT G ASSIGN TO "a12g.dat" ORGANIZATION LINE SEQUENTIAL.
I-O-CONTROL.
    APPLY COMMIT ON F G.
DATA DIVISION.
FILE SECTION.
FD F LINAGE IS LN LINES WITH FOOTING AT FT LINES AT TOP TP LINES AT BOTTOM BT.
01 R PIC X(4).
FD G RECORD VARYING FROM 1 TO 9 DEPENDING ON RL.
01 GR PIC X(9).
WORKING-STORAGE SECTION.
01 FS PIC XX VALUE "zz".
01 GRP. 03 LN PIC 99 VALUE 10. 03 FT PIC 99 VALUE 8. 03 OTH PIC X VALUE "k".
01 TP PIC 99 VALUE 1.
01 BT PIC 99 VALUE 2.
01 RL PIC 99 VALUE 4.
PROCEDURE DIVISION.
    COMMIT
    MOVE 55 TO LN FT TP BT RL
    MOVE "99" TO FS
    ROLLBACK
    DISPLAY LN FT TP BT RL FS OTH
    STOP RUN.
