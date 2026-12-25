*>--- conformance-case
*> id: goback_raising_last_none_and_not_specified
*> rules: [GR-14.9.18.4-1, GR-14.6.13.1.6-T13.106]
*> accept: {from: 2023}
*> requires: [A.3-46, A.4.12]
*> source-format: free
*>---
*> §2023:14.9.18.4 GR1 b) 3., the LAST phrase. b.: "If no exception condition is raised, the RAISING phrase is
*> ignored and no exception condition is set to exist in the activating runtime element." a.: a level-3 exception
*> for EC-USER that "is not specified in the RAISING phrase of the procedure division header" is replaced: "the
*> EC-RAISING-NOT-SPECIFIED exception condition is set to exist in the activating runtime element instead of the
*> EC-USER exception condition"; one that is specified there "is set to exist in the activating runtime element".
*> GRLNONE performs the paragraph of its USE procedure with nothing raised: no line CAUGHT. GRLOMIT raises EC-
*> USER-GRL, which its header does not name; GRLNAMED does the same and names it. The declarative of the caller
*> displays the condition and resumes after the CALL.
*> A compiler that raises something for LAST with nothing raised displays a CAUGHT line first; one that does not
*> look at the header displays the same condition twice.
>>TURN EC-ALL CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. GRLMAIN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 EXC PIC X(31).
PROCEDURE DIVISION.
DECLARATIVES.
D SECTION.
    USE AFTER EXCEPTION CONDITION EC-ALL.
D1.
    MOVE FUNCTION EXCEPTION-STATUS TO EXC
    DISPLAY "CAUGHT " EXC
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
M SECTION.
M1.
    CALL "GRLNONE"
    DISPLAY "AFTER NOTHING RAISED"
    CALL "GRLOMIT"
    DISPLAY "AFTER NOT SPECIFIED"
    CALL "GRLNAMED"
    DISPLAY "AFTER SPECIFIED"
    STOP RUN.
END PROGRAM GRLMAIN.
IDENTIFICATION DIVISION.
PROGRAM-ID. GRLNONE.
PROCEDURE DIVISION.
DECLARATIVES.
D SECTION.
    USE AFTER EXCEPTION CONDITION EC-USER.
D1.
    GOBACK RAISING LAST EXCEPTION.
END DECLARATIVES.
M SECTION.
M1.
    PERFORM D1
    DISPLAY "NOT REACHED".
END PROGRAM GRLNONE.
IDENTIFICATION DIVISION.
PROGRAM-ID. GRLOMIT.
PROCEDURE DIVISION.
DECLARATIVES.
D SECTION.
    USE AFTER EXCEPTION CONDITION EC-USER.
D1.
    GOBACK RAISING LAST EXCEPTION.
END DECLARATIVES.
M SECTION.
M1.
    RAISE EXCEPTION EC-USER-GRL
    DISPLAY "NOT REACHED".
END PROGRAM GRLOMIT.
IDENTIFICATION DIVISION.
PROGRAM-ID. GRLNAMED.
PROCEDURE DIVISION RAISING EC-USER-GRL.
DECLARATIVES.
D SECTION.
    USE AFTER EXCEPTION CONDITION EC-USER.
D1.
    GOBACK RAISING LAST EXCEPTION.
END DECLARATIVES.
M SECTION.
M1.
    RAISE EXCEPTION EC-USER-GRL
    DISPLAY "NOT REACHED".
END PROGRAM GRLNAMED.
