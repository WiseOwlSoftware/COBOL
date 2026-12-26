*>--- conformance-case
*> id: pb9763_nearer_container_names_hide_the_outer_ones_in_the_data_division
*> rules: [GR-8.4.6.2.1-3, 2014-GR-8.4.5.1-3, 2002-GR-8.4.5.1-3]
*> accept: {from: 2002}
*> requires: [A.3-37, A.4.11]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB9763 - §2023:8.4.6.2.1 GR3 b) 1. (§2014:8.4.5.1 GR3 b) 1., §2002:8.4.5.1 GR3 b) 1.): "The item in source element A if the
*> name is declared in source element A", A being the program that directly contains B. PB9763NO declares the GLOBAL constant KG = 5 and
*> the GLOBAL type TT, X(5). PB9763NA, in it, declares a GLOBAL item KG with the value 3 and a GLOBAL type TT, X(3). PB9763NB, in
*> PB9763NA, declares neither.
*>   V TYPE TT is PB9763NA's: [mid], and LENGTH OF V is 3, so Z is X(3): [abc].
*>   LINAGE IS KG is PB9763NA's item: a page of 3 lines, so four WRITE BEFORE 1 leave LINAGE-COUNTER at 2, 3, 1 and 2, the third at a
*>   page overflow (E). The constant of PB9763NO gives 2, 3, 4 and 5.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9763NO.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 KG CONSTANT IS GLOBAL AS 5.
01 TT IS TYPEDEF GLOBAL PIC X(5) VALUE "outer".
PROCEDURE DIVISION.
    CALL "PB9763NA"
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9763NA.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 KG IS GLOBAL PIC 9 VALUE 3.
01 TT IS TYPEDEF GLOBAL PIC X(3) VALUE "mid".
PROCEDURE DIVISION.
    CALL "PB9763NB"
    EXIT PROGRAM.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9763NB.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "PB9763NB.TXT".
DATA DIVISION.
FILE SECTION.
FD F LINAGE IS KG LINES.
01 FR PIC X(4).
WORKING-STORAGE SECTION.
01 V TYPE TT.
01 K CONSTANT AS LENGTH OF V.
01 Z PIC X(K) VALUE "abc".
01 LC PIC 9.
PROCEDURE DIVISION.
    DISPLAY "[" V "][" Z "]"
    OPEN OUTPUT F
    PERFORM 4 TIMES
        WRITE FR FROM "a" BEFORE ADVANCING 1 LINE
            AT END-OF-PAGE DISPLAY "E"
        END-WRITE
        MOVE LINAGE-COUNTER TO LC
        DISPLAY LC
    END-PERFORM
    CLOSE F
    EXIT PROGRAM.
END PROGRAM PB9763NB.
END PROGRAM PB9763NA.
END PROGRAM PB9763NO.
