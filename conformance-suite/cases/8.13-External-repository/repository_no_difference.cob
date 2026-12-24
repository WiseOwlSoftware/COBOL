*>--- conformance-case
*> id: repository_no_difference
*> rules: [GR-8.13-p4, 2002-GR-8.13-p5, 2014-GR-8.13-p4]
*> accept: {from: 2002}
*> files: [C8BREPU.cbl]
*> compilations: ["C8BREPU.cbl update", "{self} check"]
*> source-format: free
*>---
*> §2023:8.13 p4: "The implementor shall provide a mechanism that allows
*> the user to specify whether to flag differences in prototypes and
*> definitions in the compilation group from the information in the
*> external repository." The first compilation puts the signature of
*> C8BREPU there, with a parameter PIC X(4). The prototype here has the
*> same signature, so there is nothing to flag though the flagging is asked
*> for.
*> The control of repository_difference_flagged.
PROGRAM-ID. C8BREPU PROTOTYPE. DATA DIVISION. LINKAGE SECTION. 01 N PIC X(4). PROCEDURE DIVISION USING N. END PROGRAM C8BREPU. *> <<
IDENTIFICATION DIVISION.
PROGRAM-ID. C8BREPS.
PROCEDURE DIVISION.
M1.
    DISPLAY "COMPILED"
    STOP RUN.
END PROGRAM C8BREPS.
