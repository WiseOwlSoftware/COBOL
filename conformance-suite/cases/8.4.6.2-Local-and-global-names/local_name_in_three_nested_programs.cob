*>--- conformance-case
*> id: local_name_in_three_nested_programs
*> rules: [SR-8.4.6.2.1-p1, GR-8.4.6.2.2-p2, 2014-GR-8.4.5.1.1-p1, 2014-GR-8.4.5.1.1-p2, 2002-GR-8.4.5.1.1-p2]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:8.4.6.2.1: "A local name may be referenced only in the source element in which it is declared." §2023:8.4.6.2.2: "When a
*> condition-name, constant-name, data-name, file-name, record-name, report-name, screen-name, or type-name is not a global name,
*> it is a local name."
*> S23C8LNA contains S23C8LNB, which contains S23C8LNC. A gives each of six kinds of name the GLOBAL clause; B gives the same names
*> to items of its own without it, so they are local to B. In B each name is B's; in C, which declares none of them, the names of B
*> cannot be referenced, so each is A's: the data item, the condition-name on it, the constant, the type, and the file and its
*> record (each file has one record with the letter of its program). The type of A has 3 characters and that of B 4, so C-T.
*> moved to an item of the type in C is C-T. (Report-names are in local_report_name.)
*> COND is false for the A-X of A and true for the B-X. of B, so NOT COND in C is the condition of A.
*> Fails if a name without the GLOBAL clause is seen in a contained program.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23C8LNA.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "S23C8FA".
DATA DIVISION.
FILE SECTION.
FD F IS GLOBAL.
01 R PIC X(3).
WORKING-STORAGE SECTION.
01 X PIC X(3) IS GLOBAL VALUE "A-X".
   88 COND VALUE "C-X".
01 K CONSTANT IS GLOBAL AS "A-K".
01 T TYPEDEF IS GLOBAL.
   05 V PIC X(3).
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT F
    MOVE "A-F" TO R
    WRITE R
    CLOSE F
    CALL "S23C8LNB"
    DISPLAY "A: " X
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23C8LNB.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "S23C8FB".
DATA DIVISION.
FILE SECTION.
FD F.
01 R PIC X(4).
WORKING-STORAGE SECTION.
01 X PIC X(4) VALUE "B-X.".
   88 COND VALUE "B-X.".
01 K CONSTANT AS "B-K.".
01 T TYPEDEF.
   05 V PIC X(4).
01 I TYPE T.
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT F
    MOVE "B-F." TO R
    WRITE R
    CLOSE F
    OPEN INPUT F
    READ F
    CLOSE F
    MOVE "B-T." TO V OF I
    DISPLAY "B: " X " " K " " V OF I " " R
    IF COND DISPLAY "B: COND" ELSE DISPLAY "B: NOT COND" END-IF
    CALL "S23C8LNC"
    DISPLAY "B: " X
    GOBACK.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23C8LNC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 I TYPE T.
PROCEDURE DIVISION.
MAIN-P.
    OPEN INPUT F
    READ F
    CLOSE F
    MOVE "C-T." TO V OF I
    DISPLAY "C: " X " " K " " V OF I " " R
    IF COND DISPLAY "C: COND" ELSE DISPLAY "C: NOT COND" END-IF
    MOVE "C-X" TO X
    GOBACK.
END PROGRAM S23C8LNC.
END PROGRAM S23C8LNB.
END PROGRAM S23C8LNA.
