*>--- conformance-case
*> id: rewrite_without_read_each_organization
*> rules: [GR-14.9.35.4-5,
*>    2014-GR-14.9.33.3-4,
*>    2002-GR-14.8.33.3-4,
*>    GR-14.9.35.4-3,
*>    2014-GR-14.9.33.3-2,
*>    2002-GR-14.8.33.3-2, 2002-GR-9.1.12.6-1, 2014-GR-9.1.12.6-1]
*> accept: {from: 2002}
*> requires: [A.3-31, A.3-32, A.3-35, A.4.12]
*> source-format: free
*>---
*> §2023:14.9.35.4 GR5: "the immediately previous input-output statement executed that referenced this file connector shall
*> have been a successfully executed READ statement. If this is not true, the I-O status in the rewrite file connector is set
*> to '43'". One leg per organization for: no READ since OPEN, a second REWRITE, an unsuccessful REWRITE, an unsuccessful
*> OPEN (41), a START, a DELETE, a READ at end. The record read back after the refused REWRITEs is the first REWRITE's.
*> GR3: "If the open mode is some other value or the file is not open, the I-O status in the rewrite file connector is set to
*> '49'". The files are at last open in the input mode; each REWRITE follows a successful READ, so 43 does not apply, and is
*> 49; it changes no record and moves no position (GR13), so the next READ gives the next record.
*> What follows a fatal I-O status that no procedure handles is the implementor's, so a USE procedure leaves by RESUME.
*> §2014:14.9.33.3 GR4 and §2002:14.8.33.3 GR4 are the same rule. The action after a fatal status is the implementor's
*> (§2002:9.1.12), so the USE procedure leaves by RESUME. F has records of 3 to 5 characters, so a record of 3 is one of its
*> records and cannot replace one of 5 (44).
*> Fails if one of the organizations lets a REWRITE without its READ change a record, or gives another status.
IDENTIFICATION DIVISION.
PROGRAM-ID. RW43ORG.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "RW43F.DAT" FILE STATUS IS S.
    SELECT R ASSIGN TO "RW43R.DAT" ORGANIZATION IS RELATIVE
        ACCESS MODE IS SEQUENTIAL RELATIVE KEY IS K FILE STATUS IS S.
    SELECT X ASSIGN TO "RW43X.DAT" ORGANIZATION IS INDEXED
        ACCESS MODE IS SEQUENTIAL RECORD KEY IS XK FILE STATUS IS S.
DATA DIVISION.
FILE SECTION.
FD F RECORD IS VARYING IN SIZE FROM 3 TO 5 CHARACTERS.
01 FR PIC X(5).
01 FS PIC X(3).
FD R.
01 RR PIC X(5).
FD X.
01 XR.
   02 XK PIC X(2).
   02 XD PIC X(3).
WORKING-STORAGE SECTION.
01 S PIC XX.
01 K PIC 99.
PROCEDURE DIVISION.
DECLARATIVES.
D1 SECTION.
    USE AFTER STANDARD EXCEPTION PROCEDURE ON F R X.
D1-P.
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN-S SECTION.
M.
    OPEN OUTPUT F R X.
    WRITE FR FROM "AAAAA". WRITE FR FROM "BBBBB".
    WRITE RR FROM "AAAAA". WRITE RR FROM "BBBBB".
    WRITE XR FROM "AAAAA". WRITE XR FROM "BBBBB".
    CLOSE F R X.
    OPEN I-O F R X.
    REWRITE FR. DISPLAY "F NO READ " S.
    REWRITE RR. DISPLAY "R NO READ " S.
    REWRITE XR. DISPLAY "X NO READ " S.
    READ F. REWRITE FR FROM "11111". DISPLAY "F READ " S.
    REWRITE FR FROM "22222". DISPLAY "F TWICE " S.
    READ R. REWRITE RR FROM "11111". DISPLAY "R READ " S.
    REWRITE RR FROM "22222". DISPLAY "R TWICE " S.
    READ X. REWRITE XR FROM "AA111". DISPLAY "X READ " S.
    REWRITE XR FROM "AA222". DISPLAY "X TWICE " S.
    READ F. REWRITE FS FROM "xyz". DISPLAY "F SIZE " S.
    REWRITE FR FROM "33333". DISPLAY "F AFTER SIZE " S.
    READ X. REWRITE XR FROM "ZZ333" INVALID KEY CONTINUE END-REWRITE.
    DISPLAY "X KEY " S.
    REWRITE XR FROM "BB333". DISPLAY "X AFTER KEY " S.
    READ R. OPEN I-O R. DISPLAY "R OPEN " S.
    REWRITE RR FROM "33333". DISPLAY "R AFTER OPEN " S.
    MOVE 1 TO K. START R KEY IS = K. DISPLAY "R START " S.
    REWRITE RR FROM "33333". DISPLAY "R AFTER START " S.
    READ R. READ R. DELETE R. DISPLAY "R DELETE " S.
    REWRITE RR FROM "33333". DISPLAY "R AFTER DELETE " S.
    READ F AT END DISPLAY "F AT END " S END-READ.
    REWRITE FR FROM "33333". DISPLAY "F AFTER AT END " S.
    CLOSE F R X.
    OPEN INPUT F R X.
    READ F. DISPLAY FR. REWRITE FR FROM "44444". DISPLAY "F INPUT " S.
    READ F. DISPLAY FR.
    READ R. DISPLAY RR. REWRITE RR FROM "44444". DISPLAY "R INPUT " S.
    READ X. DISPLAY XR. REWRITE XR FROM "AA444". DISPLAY "X INPUT " S.
    READ X. DISPLAY XR.
    CLOSE F R X.
    STOP RUN.
