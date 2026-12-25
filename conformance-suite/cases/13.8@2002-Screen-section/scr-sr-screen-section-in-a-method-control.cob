*>--- conformance-case
*> id: scr-sr-screen-section-in-a-method-control
*> rules: [2002-SR-13.8.2-1, 2014-SR-13.9.2-1, SR-13.9.3-1]
*> accept: {from: 2002}
*> requires: [A.4.2, A.4.10]
*> source-format: free
*> portable: unverified
*>---
*> The control of scr-sr-screen-section-in-a-method: the same program with the screen section in the data division of
*> the instance definition, in place of the data division of its method. The program after the class (SRX001M there,
*> SRC001M here) is what the run of the control executes.
IDENTIFICATION DIVISION.
CLASS-ID. SRC001 INHERITS BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
IDENTIFICATION DIVISION.
OBJECT.
DATA DIVISION.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 VALUE "A".
PROCEDURE DIVISION.
IDENTIFICATION DIVISION.
METHOD-ID. SHOW-IT.
PROCEDURE DIVISION.
    CONTINUE.
END METHOD SHOW-IT.
END OBJECT.
END CLASS SRC001.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRC001M.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
END PROGRAM SRC001M.
