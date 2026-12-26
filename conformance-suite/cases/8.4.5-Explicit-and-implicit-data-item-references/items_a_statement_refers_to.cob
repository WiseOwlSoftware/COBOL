*>--- conformance-case
*> id: items_a_statement_refers_to
*> rules: [GR-8.4.5-p1, GR-8.4.5-p2, GR-8.4.5-p3, GR-8.4.5-p4, GR-8.4.5-p5,
*>    GR-8.4.6.1-p1, 2014-GR-8.4.4-p6, GR-8.4.5-p6]
*> accept: {from: 2014}
*> source-format: free
*>---
*> §2023:8.4.5: a procedure division statement refers to the items whose names are written in it (explicit) and to other items that
*> contribute to its execution or are affected by it (implicit); a clause of the environment or data division names the items of
*> the implicit references, and the scope of names (§2023:8.4.6) applies where the name is written.
*> F, its record and TAB are global. RK, FS and N are named in the RELATIVE KEY, FILE STATUS and OCCURS DEPENDING ON clauses of
*> S23C8REF. The contained program S23C8REI has items RK, FS and N of its own. A name in a statement there is its own item; READ F
*> and MOVE TAB there write no such name, and use the items of S23C8REF:
*>  READ F takes the outer RK, 2, not the inner 9: record 2, and sets the outer FS to 00; the inner FS stays ??.
*>  READ F NEXT RECORD sets the outer RK to 3; the inner RK stays 9.
*>  MOVE TAB moves the outer N, 2, elements of ABCDE, not the inner 5; after ADD 1 TO N there, the inner N is 6, the outer 2.
*> Fails if a clause's item is looked for where the statement is instead of where the clause is, or if a written name is not the
*> nearest one.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23C8REF.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "S23C8RF"
        ORGANIZATION IS RELATIVE ACCESS MODE IS DYNAMIC
        RELATIVE KEY IS RK FILE STATUS IS FS.
DATA DIVISION.
FILE SECTION.
FD F IS GLOBAL.
01 R PIC X(3).
WORKING-STORAGE SECTION.
01 RK PIC 9(4) IS GLOBAL VALUE 0.
01 FS PIC XX IS GLOBAL VALUE "--".
01 N PIC 9 IS GLOBAL VALUE 5.
01 TAB IS GLOBAL.
   05 T PIC X OCCURS 1 TO 5 TIMES DEPENDING ON N.
01 E PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT F
    MOVE 1 TO RK
    WRITE R FROM "ONE"
    MOVE 2 TO RK
    WRITE R FROM "TWO"
    MOVE 3 TO RK
    WRITE R FROM "THR"
    CLOSE F
    OPEN INPUT F
    MOVE "ABCDE" TO TAB
    MOVE 2 TO N
    MOVE 2 TO RK
    MOVE "--" TO FS
    CALL "S23C8REI"
    MOVE RK TO E
    DISPLAY "OUTER RK " E " FS " FS
    MOVE N TO E
    DISPLAY "OUTER N " E
    CLOSE F
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23C8REI.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 RK PIC 9(4) VALUE 9.
01 FS PIC XX VALUE "??".
01 N PIC 9 VALUE 5.
01 X PIC X(5).
01 E PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    READ F
    DISPLAY "READ " R
    READ F NEXT RECORD
    DISPLAY "NEXT " R
    MOVE TAB TO X
    DISPLAY "TABLE [" X "]"
    ADD 1 TO N
    MOVE N TO E
    DISPLAY "INNER N " E
    MOVE RK TO E
    DISPLAY "INNER RK " E " FS " FS
    GOBACK.
END PROGRAM S23C8REI.
END PROGRAM S23C8REF.
