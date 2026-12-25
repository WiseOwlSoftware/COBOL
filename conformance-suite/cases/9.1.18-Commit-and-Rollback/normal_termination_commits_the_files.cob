*>--- conformance-case
*> id: normal_termination_commits_the_files
*> rules: [GR-9.1.18.5-p1]
*> accept: {from: 2023}
*> requires: [A.3-6, A.4.3]
*> source-format: free
*> output-file: {name: NORMEND.DAT, expected: normal_termination_commits_the_files.dat}
*>---
*> §2023:9.1.18.5: "When a run unit terminates normally, all file changes are permanently committed."
*> C1C1C1C1 is written before the COMMIT statement and N2N2N2N2 after it. STOP RUN ends the run unit with the file
*> open and no second COMMIT. NORMEND.DAT must hold both records. A compiler that rolls back what no COMMIT statement
*> made permanent leaves C1C1C1C1 alone, as abnormal_termination_rolls_back does after an abnormal termination.
IDENTIFICATION DIVISION.
PROGRAM-ID. NORMCOM.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "NORMEND.DAT" ORGANIZATION IS LINE SEQUENTIAL.
I-O-CONTROL.
    APPLY COMMIT ON F.
DATA DIVISION.
FILE SECTION.
FD F.
01 FR PIC X(8).
PROCEDURE DIVISION.
MAIN-PARA.
    OPEN OUTPUT F
    MOVE "C1C1C1C1" TO FR
    WRITE FR
    COMMIT
    MOVE "N2N2N2N2" TO FR
    WRITE FR
    DISPLAY "BEFORE THE END"
    STOP RUN.
END PROGRAM NORMCOM.
