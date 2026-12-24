*>--- conformance-case
*> id: 2002-GR-14_8_38_3-2-2
*> rules: [GR-14.9.42.4-5, 2002-GR-14.8.38.3-2, 2002-GR-14.8.38.3-5]
*> accept: {from: 2002}
*> source-format: free
*> portable: unverified
*>---
*> §2002:14.8.38.3 GR2: "If the ERROR phrase is specified, the operating system will indicate an error termination of
*> the run unit if such a capability exists within the operating system." §2002:14.8.38.3 GR5: "Any constraints on the
*> value of literal-1 or the contents of the data item referenced by identifier-1 are defined by the implementor".
*> WiseOwl COBOL's determination (docs/CONFORMANCE.md 2002-DOC-B.3-31 and 2002-DOC-B.1-156): no value is refused, the
*> integer of the STATUS phrase becomes the exit code, and ERROR without one gives exit code 1. The exit status is not
*> judged here (the tests of StopGobackExitCodeTests read it); the output shows that the statement with ERROR and a
*> status, here 4294967296, which no operating system takes as it is, compiles and ends the run unit. The row is ruled
*> implementor-only (conformance-suite/implementor-only.json); this test pins the choice.
*> §2023:14.9.42.4 GR5 has the same words.
IDENTIFICATION DIVISION.
PROGRAM-ID. STOPERS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 WS-CODE PIC 9(10) VALUE 4294967296.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "BEFORE STOP"
    STOP RUN WITH ERROR STATUS WS-CODE.
NEVER-PARA.
    DISPLAY "AFTER STOP".
