*>--- conformance-case
*> id: stop_run_with_normal
*> rules: [2002-GR-14.8.38.3-3, 2014-GR-14.9.38.3-3, GR-14.9.42.4-3,
*>    FMT-14.9.42.2, 2002-FMT-14.8.38.1, 2014-FMT-14.9.38.1]
*> accept: {from: 2002}
*> requires: [A.3-44]
*> termination: normal
*> source-format: free
*>---
*> §2023:14.9.42.4 GR3: "If the NORMAL phrase is specified, the operating system will indicate a normal termination of
*> the run unit if such a capability exists within the operating system" (§2014:14.9.38.3 GR3 and §2002:14.8.38.3 GR3
*> likewise).
*> The capability is A.3-44 (§2002:B.3 item 31, §2014:A.3 item 38, §2023:A.3 item 44: "The capability of indicating
*> abnormal termination of the run unit is dependent on the capabilities of the processor"), and the adapter says which
*> exit statuses indicate which termination.
*> Fails if the phrase is taken for the ERROR phrase, or if the statement does not end the run unit.
IDENTIFICATION DIVISION.
PROGRAM-ID. STOPNRMP.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "BEFORE THE END"
    STOP RUN WITH NORMAL.
NEVER-PARA.
    DISPLAY "AFTER THE END".
