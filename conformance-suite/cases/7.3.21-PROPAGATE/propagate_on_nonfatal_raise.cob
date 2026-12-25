*>--- conformance-case
*> id: propagate_on_nonfatal_raise
*> rules: [GR-7.3.21.4-2, GR-14.9.29.4-1, GR-14.6.13.1.4-4, 2002-GR-14.5.12.1.5-T14.18, 2014-GR-14.6.12.1.5-T14.23, GR-14.6.13.1.6-T13.34,
*>    2002-GR-14.5.12.1.3-3, 2014-GR-14.6.12.1.3-3]
*> accept: {from: 2002}
*> requires: [A.3-46, A.4.12]
*> source-format: free
*>---
*> A nonfatal exception condition that nothing handles is not propagated under >>PROPAGATE ON: execution continues
*> after the statement (docs/conformance/3/D-PROP.md).
*>
*> THE RULES:
*>  §2023:14.9.29.4 GR1 NOTE - "For nonfatal exception conditions where there are no applicable exception
*>    processing procedures, the RAISE statement acts as a CONTINUE statement."
*>  §2014:14.9.28.3 GR1 - "If there is no applicable declarative and the exception condition is nonfatal,
*>    processing continues with the statement following the RAISE statement."
*>  §2002:14.8.28.3 GR3 - "The effect of the RAISE statement is the same as that of a CONTINUE statement if one of
*>    the following is true:" a) "Exception-name-1 is specified, the exception condition is non-fatal, and there
*>    is no applicable declarative."
*>  §2023:14.6.13.1.3 GR6 - the step that propagates is one of the order for a fatal exception condition.
*>
*> PRNFA calls four programs under PROPAGATE ON; a condition propagated to it runs its USE procedure, which displays
*> "A CAUGHT" and the exception-name.
*>  PRNFB: a user-defined condition, always nonfatal, is raised: "B CONTINUES".
*>  PRNFC: the nonfatal EC-OVERFLOW-STRING is raised by RAISE: "C CONTINUES".
*>  PRNFD (control): its own declarative ends with GOBACK RAISING LAST EXCEPTION, so the same nonfatal condition is
*>    propagated: "A CAUGHT EC-OVERFLOW-STRING".
*>  PRNFE (control): the fatal EC-SIZE-ZERO-DIVIDE is propagated: "A CAUGHT EC-SIZE-ZERO-DIVIDE".
*>
*> WHY EACH LEG CAN FAIL: a compiler that propagates every condition displays "A CAUGHT" for B and C; one that
*> propagates none loses the line of D or E.
>>TURN EC-ALL CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. PRNFA.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 NAME PIC X(31).
PROCEDURE DIVISION.
DECLARATIVES.
D SECTION.
    USE AFTER EXCEPTION CONDITION EC-ALL.
D-P.
    MOVE FUNCTION EXCEPTION-STATUS TO NAME
    DISPLAY "A CAUGHT " NAME
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
M SECTION.
M-P.
    CALL "PRNFB"
    CALL "PRNFC"
    CALL "PRNFD"
    CALL "PRNFE"
    DISPLAY "A ENDS"
    STOP RUN.
END PROGRAM PRNFA.
>>PROPAGATE ON
IDENTIFICATION DIVISION.
PROGRAM-ID. PRNFB.
PROCEDURE DIVISION.
P.
    RAISE EXCEPTION EC-USER-DEMO
    DISPLAY "B CONTINUES"
    GOBACK.
END PROGRAM PRNFB.
IDENTIFICATION DIVISION.
PROGRAM-ID. PRNFC.
PROCEDURE DIVISION.
P.
    RAISE EXCEPTION EC-OVERFLOW-STRING
    DISPLAY "C CONTINUES"
    GOBACK.
END PROGRAM PRNFC.
IDENTIFICATION DIVISION.
PROGRAM-ID. PRNFD.
PROCEDURE DIVISION.
DECLARATIVES.
D SECTION.
    USE AFTER EXCEPTION CONDITION EC-OVERFLOW-STRING.
D-P.
    GOBACK RAISING LAST EXCEPTION.
END DECLARATIVES.
M SECTION.
M-P.
    RAISE EXCEPTION EC-OVERFLOW-STRING
    DISPLAY "D CONTINUES"
    GOBACK.
END PROGRAM PRNFD.
IDENTIFICATION DIVISION.
PROGRAM-ID. PRNFE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 Z PIC 9 VALUE 0.
01 X PIC 9(4) VALUE 10.
PROCEDURE DIVISION.
P.
    DIVIDE Z INTO X
    DISPLAY "E CONTINUES"
    GOBACK.
END PROGRAM PRNFE.
