*>--- conformance-case
*> id: use_global_procedure_selected_at_end_of_file
*> rules: [2002-GR-14.8.45.3-4, 2014-GR-14.9.45.3-4, GR-14.9.49.4-4,
*>    2002-FMT-14.8.45.1, 2014-FMT-14.9.45.1, FMT-14.9.49.2, 2002-SR-14.8.45.2-8, 2014-SR-14.9.45.2-8, SR-14.9.49.3-8]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:14.9.49.4 GR4 (§2014:14.9.45.3 GR4, §2002:14.8.45.3 GR4): the order in
*> which a declarative is selected. A contains B and B contains C. Each reads
*> the empty file GF without an AT END phrase, status 10, and closes it.
*> B has a procedure of its own, which is selected before the global one of A
*> (a). C has none; that of B is not GLOBAL, so the step goes on to A (b,
*> "repeated"). A selects its own. A compiler that takes the outermost
*> procedure first shows no line of B; one that takes the nearest procedure
*> without regard to GLOBAL shows the line of B for C; one that stops at B
*> shows no line for C.
IDENTIFICATION DIVISION.
PROGRAM-ID. USEGLSEL.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT GF ASSIGN TO "useglsel.dat"
        FILE STATUS IS GF-ST.
DATA DIVISION.
FILE SECTION.
FD GF GLOBAL.
01 GF-REC PIC X(10).
WORKING-STORAGE SECTION.
01 GF-ST PIC XX VALUE "00" GLOBAL.
PROCEDURE DIVISION.
DECLARATIVES.
A-D SECTION.
    USE GLOBAL AFTER STANDARD ERROR PROCEDURE ON GF.
A-P.
    DISPLAY "GLOBAL PROCEDURE OF A " GF-ST.
END DECLARATIVES.
A-MAIN SECTION.
A-1.
    OPEN OUTPUT GF
    CLOSE GF
    CALL "USEGLSELB"
    DISPLAY "A READS"
    OPEN INPUT GF
    READ GF
    CLOSE GF
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. USEGLSELB.
PROCEDURE DIVISION.
DECLARATIVES.
B-D SECTION.
    USE AFTER STANDARD ERROR PROCEDURE ON GF.
B-P.
    DISPLAY "PROCEDURE OF B " GF-ST.
END DECLARATIVES.
B-MAIN SECTION.
B-1.
    DISPLAY "B READS"
    OPEN INPUT GF
    READ GF
    CLOSE GF
    CALL "USEGLSELC"
    EXIT PROGRAM.
IDENTIFICATION DIVISION.
PROGRAM-ID. USEGLSELC.
PROCEDURE DIVISION.
C-1.
    DISPLAY "C READS"
    OPEN INPUT GF
    READ GF
    CLOSE GF
    EXIT PROGRAM.
END PROGRAM USEGLSELC.
END PROGRAM USEGLSELB.
END PROGRAM USEGLSEL.
