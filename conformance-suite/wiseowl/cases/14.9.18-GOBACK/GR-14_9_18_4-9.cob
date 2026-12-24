*>--- conformance-case
*> id: GR-14_9_18_4-9
*> rules: [GR-14.9.18.4-9]
*> accept: {from: 2023}
*> source-format: free
*> portable: unverified
*>---
*> §2023:14.9.18.4 GR9: a GOBACK in the main program without the ERROR or the NORMAL phrase indicates a normal termination
*> "if such a capability exists within the operating system unless error termination has been indicated by an implementor-
*> defined mechanism". WiseOwl COBOL's determination: exit code 0. The exit status is not judged here
*> (StopGobackExitCodeTests reads it); the output shows that the statement ends the run unit. The row is ruled implementor-
*> only (conformance-suite/implementor-only.json); this test pins the choice.
IDENTIFICATION DIVISION.
PROGRAM-ID. GOBPLN23.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "BEFORE GOBACK"
    GOBACK.
NEVER-PARA.
    DISPLAY "AFTER GOBACK".
