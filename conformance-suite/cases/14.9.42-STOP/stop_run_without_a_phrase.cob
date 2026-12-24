*>--- conformance-case
*> id: stop_run_without_a_phrase
*> rules: [2002-GR-14.8.38.3-4, 2014-GR-14.9.38.3-4, GR-14.9.42.4-4]
*> accept: {from: 2002}
*> requires: [A.3-44]
*> termination: normal
*> source-format: free
*>---
*> §2023:14.9.42.4 GR4: "If neither the ERROR phrase nor the NORMAL phrase is specified, the operating system will
*> indicate a normal termination of the run unit if such a capability exists within the operating system unless error
*> termination has been indicated by an implementor-defined mechanism" (§2014:14.9.38.3 GR4 and §2002:14.8.38.3 GR4
*> likewise). The program uses no such mechanism.
*> The capability is A.3-44 (§2002:B.3 item 31, §2014:A.3 item 38, §2023:A.3 item 44: "The capability of indicating
*> abnormal termination of the run unit is dependent on the capabilities of the processor"), and the adapter says which
*> exit statuses indicate which termination.
*> Fails if a STOP statement without a phrase indicates an error termination, or does not end the run unit.
IDENTIFICATION DIVISION.
PROGRAM-ID. STOPNONP.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "BEFORE THE END"
    STOP RUN.
NEVER-PARA.
    DISPLAY "AFTER THE END".
