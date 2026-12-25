*>--- conformance-case
*> id: repository_definition_difference_flagged
*> rules: [GR-8.13-p4, 2002-GR-8.13-p5, 2014-GR-8.13-p4]
*> accept: {from: 2002}
*> flag: {kind: repository, at: {from: 2002}}
*> control: repository_definition_no_difference
*> files: [C8BREPU.cbl]
*> compilations: ["C8BREPU.cbl update", "{self} check"]
*> source-format: free
*>---
*> §2023:8.13 p4 (§2002:8.13 p5, §2014:8.13 p4): "The implementor shall
*> provide a mechanism that allows the user to specify whether to flag
*> differences in prototypes and definitions in the compilation group from
*> the information in the external repository."
*> The first compilation puts the signature of C8BREPU there, with a
*> parameter PIC X(4). The second program of this compilation group is a
*> definition of C8BREPU whose parameter is PIC 9(8), and the flagging is
*> asked for.
*> Fails if the difference draws no diagnostic that the definition of the
*> control, with the parameter PIC X(4), does not draw: the compiler
*> compares the prototypes alone.
*> The text does not say at which line of a definition a difference is
*> reported, so the definition is one line.
IDENTIFICATION DIVISION.
PROGRAM-ID. C8BRDD.
PROCEDURE DIVISION.
M1.
    DISPLAY "COMPILED"
    STOP RUN.
END PROGRAM C8BRDD.
PROGRAM-ID. C8BREPU. DATA DIVISION. LINKAGE SECTION. 01 N PIC 9(8). PROCEDURE DIVISION USING N. P1. GOBACK. END PROGRAM C8BREPU. *> <<
