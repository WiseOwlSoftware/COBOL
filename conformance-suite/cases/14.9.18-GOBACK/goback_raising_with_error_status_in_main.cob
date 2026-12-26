*>--- conformance-case
*> id: goback_raising_with_error_status_in_main
*> rules: [GR-14.9.18.4-3]
*> accept: {from: 2023}
*> requires: [A.3-44]
*> termination: error
*> source-format: free
*>---
*> §2023:14.9.18.4 GR3: in a program that is not under the control of a calling runtime element, "the program operates
*> as if executing a STOP statement, with a status phrase, if any. A RAISING phrase, if specified, is ignored."
*> The GOBACK has both phrases. The RAISING phrase is ignored: checking for the condition is on, and its USE procedure,
*> which displays a line, is not executed. The status phrase is not: the run unit ends with an error termination.
*> Fails if the status phrase is dropped together with the RAISING phrase (the run unit then ends normally), or if the
*> condition is raised.
>>TURN EC-USER-GRE CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. GRMERR.
PROCEDURE DIVISION RAISING EC-USER-GRE.
DECLARATIVES.
D SECTION.
    USE AFTER EXCEPTION CONDITION EC-USER-GRE.
D1.
    DISPLAY "RAISED".
END DECLARATIVES.
M SECTION.
M1.
    DISPLAY "BEFORE"
    GOBACK RAISING EXCEPTION EC-USER-GRE WITH ERROR STATUS.
M2.
    DISPLAY "NEXT PARAGRAPH".
END PROGRAM GRMERR.
