*>--- conformance-case
*> id: call_on_overflow_and_the_declaratives
*> rules: [2002-GR-14.8.4.3-3, 2014-GR-14.9.4.3-3]
*> accept: [2002, 2014]
*> requires: [A.3-46, A.4.12]
*> source-format: free
*>---
*> §2002:14.8.4.3 GR3g (§2014:14.9.4.3 GR3g), the CALL with the ON OVERFLOW phrase while declaratives name the conditions.
*> 1. "If the exception condition is any of the EC-PROGRAM exception conditions and an ON OVERFLOW or ON EXCEPTION
*>    phrase is specified in the CALL statement, control is transferred to imperative-statement-1."
*> 2. A declarative runs if "neither an ON OVERFLOW nor an ON EXCEPTION phrase is specified or if the exception condition
*>    is not one of the EC-PROGRAM exception conditions".
*> A: no program COVDNONE exists: imperative-statement-1 runs and the declarative does not.
*> B: the same without a phrase: the declarative runs.
*> C: the subscript of the argument is 4 in a table of 3, EC-BOUND-SUBSCRIPT: its declarative runs, ON OVERFLOW does not,
*>    and COVDSUB is not called (GR3a).
*> D: the subscript is 2: COVDSUB is called.
*> Fails if only ON EXCEPTION keeps the declarative from running (A), or if ON OVERFLOW takes every condition of the
*> CALL (C).
>>TURN EC-PROGRAM-NOT-FOUND EC-BOUND-SUBSCRIPT CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. COVDMAIN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 TT VALUE "abc".
   05 T PIC X OCCURS 3.
01 IX PIC 9.
PROCEDURE DIVISION.
DECLARATIVES.
H-1 SECTION.
    USE AFTER EXCEPTION CONDITION EC-PROGRAM-NOT-FOUND.
H-1-P.
    DISPLAY "  NOT FOUND DECLARATIVE"
    RESUME AT NEXT STATEMENT.
H-2 SECTION.
    USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
H-2-P.
    DISPLAY "  SUBSCRIPT DECLARATIVE"
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN SECTION.
MAIN-P.
    DISPLAY "A"
    CALL "COVDNONE" ON OVERFLOW DISPLAY "  OVERFLOW" END-CALL
    DISPLAY "B"
    CALL "COVDNONE"
    DISPLAY "C"
    MOVE 4 TO IX
    CALL "COVDSUB" USING T(IX) ON OVERFLOW DISPLAY "  OVERFLOW" END-CALL
    DISPLAY "D"
    MOVE 2 TO IX
    CALL "COVDSUB" USING T(IX) ON OVERFLOW DISPLAY "  OVERFLOW" END-CALL
    DISPLAY "END"
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. COVDSUB.
DATA DIVISION.
LINKAGE SECTION.
01 L PIC X.
PROCEDURE DIVISION USING L.
S-P.
    DISPLAY "  CALLED WITH " L
    GOBACK.
END PROGRAM COVDSUB.
END PROGRAM COVDMAIN.
