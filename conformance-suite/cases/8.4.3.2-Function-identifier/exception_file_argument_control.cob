*>--- conformance-case
*> id: exception_file_argument_control
*> rules: [SR-8.4.3.2.3-8, AR-15.28.3-1, AR-15.29.3-1]
*> accept: {from: 2023}
*> source-format: free
*>---
*> §2023:8.4.3.2.3 SR8, a syntax rule: "Specific rules governing the number,
*> class, category, and type of argument-1 are given for intrinsic functions
*> in the definition of that intrinsic function".
*> F1 is a file with an FD entry that the program never opens, so both values
*> are two spaces (§2023:15.28.4 RV2, §2023:15.29.4 RV2).
*> Fails if a file-name is refused.
IDENTIFICATION DIVISION.
PROGRAM-ID. EXFARG23.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F1 ASSIGN TO "exfarg1.dat".
    SELECT S1 ASSIGN TO "exfarg2.dat".
DATA DIVISION.
FILE SECTION.
FD F1.
01 F1-REC PIC X(5).
SD S1.
01 S1-REC PIC X(5).
WORKING-STORAGE SECTION.
01 W PIC X(5).
01 N PIC N(5).
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "[" FUNCTION EXCEPTION-FILE(F1) "]"
    MOVE ALL N"*" TO N
    STRING FUNCTION EXCEPTION-FILE-N(F1) DELIMITED BY SIZE INTO N
    IF N = N"  ***" DISPLAY "NATIONAL SPACES" ELSE DISPLAY "WRONG" END-IF
    STOP RUN.
