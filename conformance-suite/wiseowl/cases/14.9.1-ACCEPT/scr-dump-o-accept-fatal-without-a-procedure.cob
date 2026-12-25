*>--- conformance-case
*> id: scr-dump-o-accept-fatal-without-a-procedure
*> rules: [GR-14.9.1.4-25, 2014-GR-14.9.1.3-25, 2002-GR-14.8.1.3-25]
*> accept: {from: 2002}
*> requires: [A.4.2, A.3-44, A.3-46]
*> termination: error
*> stdin: scr-dump-o-accept-fatal-without-a-procedure.in
*> source-format: free
*> portable: unverified
*>---
*> §2023:14.9.1.4 GR25 c 1: "If the ON EXCEPTION phrase is not specified in the ACCEPT statement and there are no
*> other applicable exception processing procedures", then "If the EC-DATA-INCOMPATIBLE exception condition exists,
*> execution continues as specified in 14.6.13.1.3, Fatal exception conditions". §2023:14.9.1.4 GR21: "If
*> inconsistent data is entered into a screen item and allowed by the implementor to remain there, the
*> EC-DATA-INCOMPATIBLE exception condition is set to exist." WiseOwl COBOL's determination (row I3 of
*> docs/rearchitecture/DESIGN-screen-facility.md section 2.14): the data remains when the input ends with it in a
*> field. Checking for EC-DATA-INCOMPATIBLE is on, the operator keys two periods over the zeros of the numeric field
*> (..0 is no argument of NUMVAL) and the input ends. The statement has NOT ON EXCEPTION alone and the program has
*> no declarative, so the run unit ends there with an error termination and the line after the statement is not
*> printed.
*> A runtime that goes on to the next statement prints AFTER THE ACCEPT.
>>TURN EC-DATA-INCOMPATIBLE CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. SDXACCFA.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CRT STATUS IS WS-CRT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-CRT PIC X(4) VALUE "????".
01  WS-N PIC 9(3) VALUE 555.
01  WS-W PIC X(3) VALUE "---".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 PIC 9(3) TO WS-N.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY RESULT-GAP
    DISPLAY "BEFORE THE ACCEPT"
    ACCEPT S1
        NOT ON EXCEPTION MOVE "NOT" TO WS-W
    END-ACCEPT
    DISPLAY RESULT-GAP
    DISPLAY "AFTER THE ACCEPT"
    STOP RUN.
