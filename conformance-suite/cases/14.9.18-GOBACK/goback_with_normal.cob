*>--- conformance-case
*> id: goback_with_normal
*> rules: [GR-14.9.18.4-8]
*> accept: {from: 2023}
*> requires: [A.3-44]
*> termination: normal
*> source-format: free
*>---
*> §2023:14.9.18.4 GR8: "If the GOBACK statement is executing in a main program and the NORMAL phrase is specified, the
*> operating system will indicate a normal termination of the run unit if such a capability exists within the operating
*> system."
*> The capability is A.3-44 (§2023:A.3 item 44: "The capability of indicating abnormal termination of the run unit is
*> dependent on the capabilities of the processor"), and the adapter says which exit statuses indicate which
*> termination.
*> Fails if the phrase is taken for the ERROR phrase, or if the statement does not end the run unit.
IDENTIFICATION DIVISION.
PROGRAM-ID. GOBKNRMP.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "BEFORE THE END"
    GOBACK WITH NORMAL.
NEVER-PARA.
    DISPLAY "AFTER THE END".
