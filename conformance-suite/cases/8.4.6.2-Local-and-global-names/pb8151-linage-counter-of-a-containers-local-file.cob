*>--- conformance-case
*> id: pb8151-linage-counter-of-a-containers-local-file
*> rules: [GR-8.4.6.2.1-1, 2014-GR-8.4.5.1.5-p1]
*> source-format: free
*>---
*> kb/Work PB8151. The only file whose description generates LINAGE-COUNTER is described in the containing program without the GLOBAL
*> clause, so the register is a local name of that program (§1985:X.4.2.4 GR1, §2002:8.4.5.1.5, §2014:8.4.5.1.5, §2023:8.4.6.2.6)
*> and the contained program cannot reference it: §2023:8.4.6.2.1 GR1 takes only the global names of a containing source element. The message says so and names the file. The control with the GLOBAL clause is
*> l1c11_linage_counter_external_global.
IDENTIFICATION DIVISION.
PROGRAM-ID. P8151A.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "pb8151-linaga.txt" ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD F LINAGE IS 10 LINES.
01 R PIC X(10).
PROCEDURE DIVISION.
MAIN-PARA.
    OPEN OUTPUT F
    MOVE "A" TO R
    WRITE R AFTER ADVANCING 3 LINES
    CALL "P8151A2"
    CLOSE F
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. P8151A2.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N PIC Z9.
PROCEDURE DIVISION.
MAIN-PARA.
    MOVE LINAGE-COUNTER TO N
    DISPLAY N
    EXIT PROGRAM.
END PROGRAM P8151A2.
END PROGRAM P8151A.
