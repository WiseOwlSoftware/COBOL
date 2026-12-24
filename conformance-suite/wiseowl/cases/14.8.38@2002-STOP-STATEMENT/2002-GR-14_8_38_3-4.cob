*>--- conformance-case
*> id: 2002-GR-14_8_38_3-4
*> rules: [GR-14.9.42.4-4, 2002-GR-14.8.38.3-4]
*> accept: {from: 2002}
*> source-format: free
*> portable: unverified
*>---
*> §2002:14.8.38.3 GR4: "If neither the ERROR phrase nor the NORMAL phrase is specified, the operating system will
*> indicate a normal termination of the run unit if such a capability exists within the operating system unless error
*> termination has been indicated by an implementor-defined mechanism." WiseOwl COBOL's determination
*> (docs/CONFORMANCE.md 2002-DOC-B.3-31): exit code 0. The exit status is not judged here (the test
*> TheStopStatement_IndicatesTheTerminationToTheOperatingSystem reads it); the output shows that the STOP statement
*> without either phrase ends the run unit. The row is ruled implementor-only (conformance-suite/implementor-only.json);
*> this test pins the choice.
*> §2023:14.9.42.4 GR4 is the same rule.
IDENTIFICATION DIVISION.
PROGRAM-ID. STOPPLN.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "BEFORE STOP"
    STOP RUN.
NEVER-PARA.
    DISPLAY "AFTER STOP".
