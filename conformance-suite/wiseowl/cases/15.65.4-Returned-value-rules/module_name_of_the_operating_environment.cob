*>--- conformance-case
*> id: module_name_of_the_operating_environment
*> rules: [RV-15.65.4-3]
*> accept: {from: 2023}
*> source-format: free
*>---
*> §2023:15.65.4 RV3: "If the runtime element that is specified by the
*> keyword argument is not a COBOL runtime element, then the
*> implementor shall document what value is returned." WiseOwl COBOL
*> returns a single space for each such element (DOC-A.1-134).
*> The one element that is not COBOL in a run unit of COBOL programs is
*> the operating environment, which activated the main program:
*> ACTIVATING in the main program, and the last entry of STACK, there
*> and in a program that it calls.
*> Fails if a name of the host or of the process is returned.
IDENTIFICATION DIVISION.
PROGRAM-ID. NCMAIN.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "ACTIVATING [" FUNCTION MODULE-NAME(ACTIVATING) "]"
    DISPLAY "STACK      [" FUNCTION MODULE-NAME(STACK) "]"
    CALL "NCSUB"
    STOP RUN.
END PROGRAM NCMAIN.
IDENTIFICATION DIVISION.
PROGRAM-ID. NCSUB.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "STACK      [" FUNCTION MODULE-NAME(STACK) "]"
    GOBACK.
END PROGRAM NCSUB.
