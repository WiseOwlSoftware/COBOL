*>--- conformance-case
*> id: repository_function_difference_flagged
*> rules: [GR-8.13-p4, 2002-GR-8.13-p5, 2014-GR-8.13-p4]
*> accept: {from: 2002}
*> flag: {kind: repository, at: {from: 2002}}
*> control: repository_function_no_difference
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
*> The prototype here describes the parameter as PIC 9(8), and the flagging
*> is asked for. The compilation group is legal: the details of its own
*> prototype are the ones used.
*> Fails if the difference draws no diagnostic that the equal prototype of
*> the control does not draw: the comparison is made for programs alone.
*> The text does not say at which line of a prototype a difference is
*> reported, so the prototype is one line.
FUNCTION-ID. C8BREPF PROTOTYPE. DATA DIVISION. LINKAGE SECTION. 01 N PIC 9(8). 01 R PIC 9(4). PROCEDURE DIVISION USING N RETURNING R. END FUNCTION C8BREPF. *> <<
IDENTIFICATION DIVISION.
PROGRAM-ID. C8BRFDD.
PROCEDURE DIVISION.
M1.
    DISPLAY "COMPILED"
    STOP RUN.
END PROGRAM C8BRFDD.
