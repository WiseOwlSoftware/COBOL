*>--- conformance-case
*> id: goback_raising_in_main_ignored
*> rules: [2002-GR-14.8.17.3-2, 2014-GR-14.9.17.3-2, GR-14.9.18.4-3]
*> accept: {from: 2002}
*> termination: normal
*> requires: [A.3-44]
*> source-format: free
*>---
*> §2023:14.9.18.4 GR3 (§2014:14.9.17.3 GR2, §2002:14.8.17.3 GR2): a GOBACK in a program that is not under the
*> control of a calling runtime element operates as a STOP statement, and "A RAISING phrase, if specified, is
*> ignored."
*> Checking for the condition is on, and a USE procedure of the condition displays a line: a compiler that
*> processes the phrase runs it. The GOBACK is in a paragraph that is performed, so a compiler that only returns
*> from it displays the line AFTER.
>>TURN EC-USER-GRM CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. GRMIGN.
PROCEDURE DIVISION RAISING EC-USER-GRM.
DECLARATIVES.
D SECTION.
    USE AFTER EXCEPTION CONDITION EC-USER-GRM.
D1.
    DISPLAY "RAISED".
END DECLARATIVES.
M SECTION.
M1.
    DISPLAY "BEFORE"
    PERFORM P1
    DISPLAY "AFTER"
    STOP RUN.
P1.
    GOBACK RAISING EXCEPTION EC-USER-GRM.
P2.
    DISPLAY "NEXT PARAGRAPH".
END PROGRAM GRMIGN.
