*>--- conformance-case
*> id: use_global_of_another_open_mode_is_passed_over
*> rules: [2002-GR-14.8.45.3-4, 2014-GR-14.9.45.3-4, GR-14.9.49.4-4]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:14.9.49.4 GR4 b) (§2014:14.9.45.3 GR4 b), §2002:14.8.45.3 GR4 b)): the declarative selected is "a
*> qualifying declarative with the GLOBAL attribute in the next inclusive directly containing source element. This
*> step is repeated with the next higher directly containing source element until a declarative is selected or the
*> outermost source element is reached."
*> UGQC, without declaratives, reads the empty file GF, open in the input mode: at end, I-O status 10, not fatal.
*> UGQB, which directly contains it, has a GLOBAL USE statement for the output mode: it does not qualify, and
*> the search goes on to UGQA, whose GLOBAL USE statement names GF.
*> A compiler that takes the first GLOBAL statement on the way out, without its open mode, displays OUTPUT OF UGQB; one
*> that stops at the first containing element with a GLOBAL statement displays no line of a declarative.
IDENTIFICATION DIVISION.
PROGRAM-ID. UGQA.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT GF ASSIGN TO "ugqa.dat" ORGANIZATION IS SEQUENTIAL
        FILE STATUS IS FS.
DATA DIVISION.
FILE SECTION.
FD GF IS GLOBAL.
01 GR PIC X(3).
WORKING-STORAGE SECTION.
01 FS PIC XX GLOBAL.
PROCEDURE DIVISION.
DECLARATIVES.
A-D SECTION.
    USE GLOBAL AFTER STANDARD ERROR PROCEDURE ON GF.
A-P.
    DISPLAY "GF OF UGQA " FS.
END DECLARATIVES.
A-M SECTION.
A-1.
    OPEN OUTPUT GF
    CLOSE GF
    OPEN INPUT GF
    CALL "UGQB"
    CLOSE GF
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. UGQB.
PROCEDURE DIVISION.
DECLARATIVES.
B-D SECTION.
    USE GLOBAL AFTER STANDARD ERROR PROCEDURE ON OUTPUT.
B-P.
    DISPLAY "OUTPUT OF UGQB " FS.
END DECLARATIVES.
B-M SECTION.
B-1.
    CALL "UGQC"
    EXIT PROGRAM.
IDENTIFICATION DIVISION.
PROGRAM-ID. UGQC.
PROCEDURE DIVISION.
C-1.
    READ GF
    DISPLAY "AFTER THE READ " FS
    EXIT PROGRAM.
END PROGRAM UGQC.
END PROGRAM UGQB.
END PROGRAM UGQA.
