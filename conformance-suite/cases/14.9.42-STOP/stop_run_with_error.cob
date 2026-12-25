*>--- conformance-case
*> id: stop_run_with_error
*> rules: [2002-GR-14.8.38.3-2, 2014-GR-14.9.38.3-2, GR-14.9.42.4-2,
*>    FMT-14.9.42.2]
*> accept: {from: 2002}
*> requires: [A.3-44]
*> termination: error
*> source-format: free
*>---
*> §2023:14.9.42.4 GR2: "If the ERROR phrase is specified, the operating system will indicate an error termination of
*> the run unit if such a capability exists within the operating system" (§2014:14.9.38.3 GR2 and §2002:14.8.38.3 GR2
*> likewise).
*> The capability is A.3-44 (§2002:B.3 item 31, §2014:A.3 item 38, §2023:A.3 item 44: "The capability of indicating
*> abnormal termination of the run unit is dependent on the capabilities of the processor"), and the adapter says which
*> exit statuses indicate which termination.
*> No STATUS phrase is written, since what an operating system does with the value it is passed is not stated. Fails if
*> the ERROR phrase has no effect, or if the statement does not end the run unit.
IDENTIFICATION DIVISION.
PROGRAM-ID. STOPERRP.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "BEFORE THE END"
    STOP RUN WITH ERROR.
NEVER-PARA.
    DISPLAY "AFTER THE END".
