*>--- conformance-case
*> id: goback_without_a_phrase
*> rules: [GR-14.9.18.4-9]
*> accept: {from: 2023}
*> requires: [A.3-44]
*> termination: normal
*> source-format: free
*>---
*> §2023:14.9.18.4 GR9: "If the GOBACK statement is executing in a main program and neither the ERROR phrase nor the
*> NORMAL phrase is specified, the operating system will indicate a normal termination of the run unit if such a
*> capability exists within the operating system unless error termination has been indicated by an implementor-defined
*> mechanism." The program uses no such mechanism.
*> The capability is A.3-44 (§2023:A.3 item 44: "The capability of indicating abnormal termination of the run unit is
*> dependent on the capabilities of the processor"), and the adapter says which exit statuses indicate which
*> termination.
*> Fails if a GOBACK statement without a phrase indicates an error termination, or does not end the run unit.
IDENTIFICATION DIVISION.
PROGRAM-ID. GOBKNONP.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "BEFORE THE END"
    GOBACK.
NEVER-PARA.
    DISPLAY "AFTER THE END".
