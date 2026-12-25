*>--- conformance-case
*> id: goback_with_error
*> rules: [GR-14.9.18.4-7, FMT-14.9.18.2, GR-14.9.18.4-3]
*> accept: {from: 2023}
*> requires: [A.3-44]
*> termination: error
*> source-format: free
*>---
*> §2023:14.9.18.4 GR7: "If the GOBACK is executing in a main program and the ERROR phrase is specified, the operating
*> system will indicate an error termination of the run unit if such a capability exists within the operating system."
*> The capability is A.3-44 (§2023:A.3 item 44: "The capability of indicating abnormal termination of the run unit is
*> dependent on the capabilities of the processor"), and the adapter says which exit statuses indicate which
*> termination.
*> Fails if the ERROR phrase has no effect, or if the statement does not end the run unit.
IDENTIFICATION DIVISION.
PROGRAM-ID. GOBKERRP.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "BEFORE THE END"
    GOBACK WITH ERROR.
NEVER-PARA.
    DISPLAY "AFTER THE END".
