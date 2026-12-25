*>--- conformance-case
*> id: exit_program_raising_last
*> rules: [FMT-14.9.14.2, GR-14.6.13.1.2-1, SR-14.6.13.1.1-p8,
*>    GR-14.9.14.4-3]
*> accept: {from: 2023}
*> source-format: free
*>---
*> §2023:14.9.14.2 Format 2: EXIT PROGRAM [RAISING {EXCEPTION exception-name-1 | identifier-1 | LAST EXCEPTION}].
*> The LAST alternative is written with the word EXCEPTION and, because the word is not underlined there, without
*> it.
*> The called program raises EC-USER-EPL; its USE procedure executes EXIT PROGRAM RAISING LAST, so the same
*> condition is set to exist in the caller (§2023:14.9.14.4 GR3 b) 3.), whose USE procedure displays it. EC-USER
*> conditions are not fatal: the statement after CALL is executed.
*> A compiler that refuses a form does not translate the program; one that ignores the phrase displays no line
*> CALLER.
>>TURN EC-USER-EPL CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. EPLMAIN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 K PIC 9.
PROCEDURE DIVISION.
DECLARATIVES.
D SECTION.
    USE AFTER EXCEPTION CONDITION EC-USER-EPL.
D-P.
    DISPLAY "CALLER".
END DECLARATIVES.
M SECTION.
M-P.
    MOVE 1 TO K
    CALL "EPLSUB" USING K
    DISPLAY "AFTER LAST EXCEPTION"
    MOVE 2 TO K
    CALL "EPLSUB" USING K
    DISPLAY "AFTER LAST"
    STOP RUN.
END PROGRAM EPLMAIN.
IDENTIFICATION DIVISION.
PROGRAM-ID. EPLSUB.
DATA DIVISION.
LINKAGE SECTION.
01 K PIC 9.
PROCEDURE DIVISION USING K RAISING EC-USER-EPL.
DECLARATIVES.
D SECTION.
    USE AFTER EXCEPTION CONDITION EC-USER-EPL.
D-P.
    DISPLAY "CALLED PROGRAM"
    IF K = 1
        EXIT PROGRAM RAISING LAST EXCEPTION
    END-IF
    EXIT PROGRAM RAISING LAST.
END DECLARATIVES.
M SECTION.
M-P.
    RAISE EXCEPTION EC-USER-EPL
    DISPLAY "NOT REACHED".
END PROGRAM EPLSUB.
