*>--- conformance-case
*> id: rewrite_file_from_user_numeric_function
*> rules: [2002-SR-14.8.33.2-8]
*> accept: [2002]
*> requires: [A.3-32, A.3-35]
*> source-format: free
*>---
*> §2002:14.8.33.2 SR8: "If identifier-1 references an intrinsic function and the FILE phrase is specified, identifier-1 shall
*> reference an alphanumeric or national function." The rule restricts an intrinsic function only: RUNF is a user-defined
*> numeric function, a valid sending operand of MOVE (SR10 a)), so it is accepted. The implicit record has the description
*> of identifier-1 (§2002:14.8.33.3 GR8 b)), PIC 9(3): the characters 042, the length of the record they replace.
*> From 2014 the rule names every function, so the test stops at 2002.
*> Fails if every numeric function is refused with the FILE phrase.
IDENTIFICATION DIVISION.
FUNCTION-ID. RUNF.
DATA DIVISION.
LINKAGE SECTION.
01 RES PIC 9(3).
PROCEDURE DIVISION RETURNING RES.
F-P.
    MOVE 42 TO RES
    GOBACK.
END FUNCTION RUNF.
IDENTIFICATION DIVISION.
PROGRAM-ID. RUNFM.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    FUNCTION RUNF.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "runfm.dat" FILE STATUS IS FS.
DATA DIVISION.
FILE SECTION.
FD F.
01 F-REC PIC X(3).
WORKING-STORAGE SECTION.
01 FS PIC XX.
PROCEDURE DIVISION.
M1.
    OPEN OUTPUT F
    WRITE F-REC FROM "AAA"
    CLOSE F
    OPEN I-O F
    READ F
    REWRITE FILE F FROM RUNF
    DISPLAY "REWRITE " FS
    CLOSE F
    OPEN INPUT F
    READ F
    DISPLAY F-REC
    CLOSE F
    STOP RUN.
END PROGRAM RUNFM.
