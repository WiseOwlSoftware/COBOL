*>--- conformance-case
*> id: call_propagated_program_condition
*> rules: [2002-GR-14.8.4.3-3, 2014-GR-14.9.4.3-3, GR-14.9.4.4-3]
*> accept: {from: 2002}
*> requires: [A.3-46, A.4.12]
*> source-format: free
*>---
*> §2002:14.8.4.3 GR3h (§2014:14.9.4.3 GR3h; §2023:14.9.4.4 GR3i without ON OVERFLOW): "If the program was successfully
*> called, after control is returned from the called program the ON OVERFLOW or ON EXCEPTION phrase, if specified, is
*> ignored. If an exception condition is propagated from the called program, execution continues as specified in" the
*> rules of exception conditions; "otherwise" the NOT ON EXCEPTION phrase gets control.
*> CPPCSUB is called and propagates EC-PROGRAM-NOT-FOUND, a condition that a CALL gives to ON EXCEPTION when the program
*> was not called. Here the program was called: the declarative runs, and neither phrase does. Then the CALL of a
*> program that does not exist: ON EXCEPTION runs and the declarative does not.
*> Fails if the name of the condition alone decides that ON EXCEPTION gets control.
>>TURN EC-PROGRAM-NOT-FOUND CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. CPPCMAIN.
PROCEDURE DIVISION.
DECLARATIVES.
H SECTION.
    USE AFTER EXCEPTION CONDITION EC-PROGRAM-NOT-FOUND.
H-P.
    DISPLAY "DECLARATIVE"
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN SECTION.
MAIN-P.
    CALL "CPPCSUB"
        ON EXCEPTION DISPLAY "ON EXCEPTION"
        NOT ON EXCEPTION DISPLAY "NOT ON EXCEPTION"
    END-CALL
    DISPLAY "AFTER 1"
    CALL "CPPCNONE"
        ON EXCEPTION DISPLAY "ON EXCEPTION"
        NOT ON EXCEPTION DISPLAY "NOT ON EXCEPTION"
    END-CALL
    DISPLAY "AFTER 2"
    STOP RUN.
END PROGRAM CPPCMAIN.
IDENTIFICATION DIVISION.
PROGRAM-ID. CPPCSUB.
PROCEDURE DIVISION.
S-P.
    DISPLAY "CALLED"
    GOBACK RAISING EXCEPTION EC-PROGRAM-NOT-FOUND.
END PROGRAM CPPCSUB.
