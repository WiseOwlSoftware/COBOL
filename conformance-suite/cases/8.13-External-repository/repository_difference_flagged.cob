*>--- conformance-case
*> id: repository_difference_flagged
*> rules: [GR-8.13-p4, 2002-GR-8.13-p5, 2014-GR-8.13-p4]
*> accept: {from: 2002}
*> flag: {kind: repository, at: {from: 2002}}
*> control: repository_no_difference
*> files: [C8BREPU.cbl]
*> compilations: ["C8BREPU.cbl update", "{self} check"]
*> source-format: free
*>---
*> §2023:8.13 p4: "The implementor shall provide a mechanism that allows
*> the user to specify whether to flag differences in prototypes and
*> definitions in the compilation group from the information in the
*> external repository." The first compilation puts the signature of
*> C8BREPU there, with a parameter PIC X(4). The prototype here describes
*> that parameter as PIC 9(8), and the flagging is asked for. The program
*> is legal: with the prototype in the group "the details in the external
*> repository are ignored" (§2023:12.3.8.4 GR10b).
*> Fails if the difference draws no diagnostic that the equal prototype of
*> the control does not draw.
*> The text does not say at which line of a prototype a difference is
*> reported, so the prototype is one line.
PROGRAM-ID. C8BREPU PROTOTYPE. DATA DIVISION. LINKAGE SECTION. 01 N PIC 9(8). PROCEDURE DIVISION USING N. END PROGRAM C8BREPU. *> <<
IDENTIFICATION DIVISION.
PROGRAM-ID. C8BREPD.
PROCEDURE DIVISION.
M1.
    DISPLAY "COMPILED"
    STOP RUN.
END PROGRAM C8BREPD.
