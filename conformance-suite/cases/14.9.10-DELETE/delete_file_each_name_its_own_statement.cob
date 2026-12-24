*>--- conformance-case
*> id: delete_file_each_name_its_own_statement
*> rules: [GR-14.9.10.4-12, FMT-14.9.10.2]
*> accept: {from: 2023}
*> requires: [A.3-31]
*> source-format: free
*> portable: unverified
*>---
*> §2023:14.9.10.4 GR12: "the same as if a separate DELETE FILE statement had been written for each file-name-1 in the same order".
*> B is present (00, NOT ON EXCEPTION), A is open (41, ON EXCEPTION, GR13), C is absent (05, NOT ON EXCEPTION, GR14):
*> the phrases run once for each name, in order, and the failure of A does not stop C. The phrases are written NOT first.
IDENTIFICATION DIVISION.
PROGRAM-ID. DELFEACH.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT A ASSIGN TO "dfea.dat" FILE STATUS SA.
    SELECT B ASSIGN TO "dfeb.dat" ORGANIZATION RELATIVE FILE STATUS SB.
    SELECT C ASSIGN TO "dfec.dat" FILE STATUS SC.
DATA DIVISION.
FILE SECTION.
FD A. 01 AR PIC X(4).
FD B. 01 BR PIC X(4).
FD C. 01 CR PIC X(4).
WORKING-STORAGE SECTION.
01 SA PIC XX VALUE "--".
01 SB PIC XX VALUE "--".
01 SC PIC XX VALUE "--".
PROCEDURE DIVISION.
MAIN.
    OPEN OUTPUT B CLOSE B OPEN OUTPUT A MOVE "--" TO SA SB
    DELETE FILE B A C
        NOT ON EXCEPTION DISPLAY "OK  " SB " " SA " " SC
        ON EXCEPTION DISPLAY "EXC " SB " " SA " " SC
    END-DELETE
    CLOSE A
    OPEN INPUT B
    DISPLAY "B " SB
    DELETE FILE A
    STOP RUN.
