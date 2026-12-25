*>--- conformance-case
*> id: pb4546_resume_next_statement
*> rules: [SR-14.9.33.3-1, SR-14.9.33.3-2, SR-14.9.33.3-3, GR-9.1.13.6-5, GR-14.9.27.4-25, GR-14.9.33.4-3,
*>    2014-SR-14.9.31.2-2, 2014-SR-14.9.31.2-3, 2014-GR-9.1.12.5-4, 2014-GR-14.9.26.3-25, 2014-GR-14.9.31.3-3,
*>    2014-SR-14.9.31.2-1]
*> accept: {from: 2014}
*> requires: [A.4.12]
*> source-format: free
*>---
*> kb/Work PB4546, PB4613. Fails on the fault that record is of: the RESUME statement is refused ("'RESUME' is a reserved
*> word, but isn't supported").
*> The program is legal and prints `DECL 35` then `RESUMED 35`.
*> §2023:14.9.33.1: "The RESUME statement transfers control to a procedure-name or to the statement following the statement
*> that caused a declarative ... to be executed."
*> §2023:14.9.33.3 1): "The RESUME statement may be specified only in a declarative or in an imperative statement in a WHEN
*> phrase of an exception-checking PERFORM statement." It is in a declarative.
*> §2023:14.9.33.3 2): "The RESUME statement shall not be specified in a declarative procedure for which the GLOBAL phrase is
*> specified in the associated USE statement." The USE statement of D1 has no GLOBAL phrase.
*> §2023:14.9.33.3 3): "Procedure-name-1 shall be a procedure-name in the nondeclarative portion of the function, method, or
*> program." M2 is.
*> §2023:9.1.13.6 5): "I-O status = 35. A permanent error exists because an OPEN statement with the INPUT, I-O, or EXTEND
*> phrase is attempted on a file that is not described as optional and the physical file is not present."
*> §2023:14.9.27.4 25) d): "Any applicable USE FOR EXCEPTION or USE AFTER EXCEPTION procedure is executed as specified for
*> the rules for the USE statement." D1 runs and prints `DECL 35`.
*> §2023:14.9.27.4 25) b): "If it is enabled, the level-3 EC-I-O exception condition associated with the I-O status value is
*> set to exist." No TURN directive enables it, so the EXCEPTION-STATUS function returns spaces in D1.
*> §2023:14.9.33.4 3): "If procedure-name-1 is specified, control is transferred to procedure-name-1 as if a GO TO
*> procedure-name-1 were executed." M2 prints `RESUMED 35`.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4546FN.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F1 ASSIGN TO "rs1-missing.dat" ORGANIZATION IS SEQUENTIAL
        FILE STATUS IS FS.
DATA DIVISION.
FILE SECTION.
FD F1.
01 R1 PIC X(4).
WORKING-STORAGE SECTION.
01 FS PIC XX.
PROCEDURE DIVISION.
DECLARATIVES.
D1 SECTION.
    USE AFTER STANDARD EXCEPTION PROCEDURE ON F1.
D1-P.
    DISPLAY "DECL " FS.
    IF FUNCTION EXCEPTION-STATUS = SPACES DISPLAY "NO CONDITION" ELSE DISPLAY "CONDITION" END-IF.
    RESUME AT M2.
END DECLARATIVES.
MAIN-S SECTION.
M1.
    OPEN INPUT F1
    DISPLAY "NOT REACHED"
    STOP RUN.
M2.
    DISPLAY "RESUMED " FS
    STOP RUN.
