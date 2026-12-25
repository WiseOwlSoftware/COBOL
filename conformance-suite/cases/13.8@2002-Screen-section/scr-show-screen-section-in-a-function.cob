*>--- conformance-case
*> id: scr-show-screen-section-in-a-function
*> rules: [2002-SR-13.8.2-1, 2014-SR-13.9.2-1, SR-13.9.3-1]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-show-screen-section-in-a-function.in
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.8.2 SR1: "The screen section may be specified in a function definition or a program definition." The legal
*> side for a function definition: the function SHWFSCR has a screen section, accepts its screen record and returns
*> what the operator keyed. The keys ABC go to an item that holds spaces and the enter key ends the ACCEPT, so the
*> function gives ABC. A compiler that allows the section in a program alone does not translate the function.
*> The test scr-show-screen-section-in-a-class shows the factory definition and the instance definition.
*> The standard input holds the keys of the operator; a line end is the enter key.
*> The later texts have the same rule: §2014:13.9.2 SR1, §2023:13.9.3 SR1.
IDENTIFICATION DIVISION.
FUNCTION-ID. SHWFSCR.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-T PIC X(3) VALUE "???".
LINKAGE SECTION.
01  RES PIC X(3).
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 PIC X(3) TO WS-T.
PROCEDURE DIVISION RETURNING RES.
FUN-PARA.
    ACCEPT S1 END-ACCEPT
    MOVE WS-T TO RES
    GOBACK.
END FUNCTION SHWFSCR.
IDENTIFICATION DIVISION.
PROGRAM-ID. SHWFSCRM.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    FUNCTION SHWFSCR.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-R PIC X(3) VALUE "???".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
PROCEDURE DIVISION.
MAIN-PARA.
    MOVE FUNCTION SHWFSCR TO WS-R
    MOVE SPACES TO RESULT-LINE
    STRING "THE FUNCTION GAVE=" WS-R "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
END PROGRAM SHWFSCRM.
