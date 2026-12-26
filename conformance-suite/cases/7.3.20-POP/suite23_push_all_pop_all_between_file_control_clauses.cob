*>--- conformance-case
*> id: suite23_push_all_pop_all_between_file_control_clauses
*> rules: [SR-7.3.20.3-3, SR-7.3.22.3-3]
*> accept: {from: 2023}
*> source-format: free
*>---
*> §2023:7.3.20.3 SR3: "If ALL is specified, the POP directive shall be specified only in a compilation unit, between clauses
*> in divisions other than the procedure division, and between statements in the procedure division." §2023:7.3.22.3 SR3
*> says it of the PUSH directive.
*> The two directives stand between clauses of a file control entry, in the environment division: PUSH ALL after the
*> ORGANIZATION clause, POP ALL after the ACCESS MODE clause. The FILE STATUS clause that follows is in effect: the
*> successful OPEN statement places 00 in S.
*> Fails if the places between clauses are known for data description entries only.
IDENTIFICATION DIVISION.
PROGRAM-ID. PPFILEC.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "ppfilec.dat"
        ORGANIZATION IS SEQUENTIAL
>>PUSH ALL
        ACCESS MODE IS SEQUENTIAL
>>POP ALL
        FILE STATUS IS S.
DATA DIVISION.
FILE SECTION.
FD F.
01 F-REC PIC X(3).
WORKING-STORAGE SECTION.
01 S PIC XX VALUE "??".
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT F
    DISPLAY S
    CLOSE F
    STOP RUN.
