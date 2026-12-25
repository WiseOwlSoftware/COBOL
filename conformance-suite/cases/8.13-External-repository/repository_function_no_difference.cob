*>--- conformance-case
*> id: repository_function_no_difference
*> rules: [GR-8.13-p4, 2002-GR-8.13-p5, 2014-GR-8.13-p4]
*> accept: {from: 2002}
*> files: [C8BREPF.cbl]
*> compilations: ["C8BREPF.cbl update", "{self} check"]
*> source-format: free
*>---
*> §2023:8.13 p4 (§2002:8.13 p5, §2014:8.13 p4): "The implementor shall
*> provide a mechanism that allows the user to specify whether to flag
*> differences in prototypes and definitions in the compilation group from
*> the information in the external repository." The first compilation puts
*> the signature of the function C8BREPF there, with a parameter PIC X(4)
*> and a returning item PIC 9(4).
*> The prototype here has the same signature, so there is nothing to flag
*> though the flagging is asked for.
*> The control of repository_function_difference_flagged.
FUNCTION-ID. C8BREPF PROTOTYPE. DATA DIVISION. LINKAGE SECTION. 01 N PIC X(4). 01 R PIC 9(4). PROCEDURE DIVISION USING N RETURNING R. END FUNCTION C8BREPF. *> <<
IDENTIFICATION DIVISION.
PROGRAM-ID. C8BRFDS.
PROCEDURE DIVISION.
M1.
    DISPLAY "COMPILED"
    STOP RUN.
END PROGRAM C8BRFDS.
