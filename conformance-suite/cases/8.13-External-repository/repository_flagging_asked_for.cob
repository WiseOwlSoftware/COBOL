*>--- conformance-case
*> id: repository_flagging_asked_for
*> rules: [GR-8.13-p4, 2002-GR-8.13-p5, 2014-GR-8.13-p4]
*> accept: {from: 2002}
*> flag: {kind: repository, at: {from: 2002}}
*> control: repository_flagging_declined
*> files: [C8BREPU.cbl]
*> compilations: ["C8BREPU.cbl update", "{self} check"]
*> source-format: free
*>---
*> §2023:8.13 p4: "The implementor shall provide a mechanism that allows
*> the user to specify whether to flag differences in prototypes and
*> definitions in the compilation group from the information in the
*> external repository." The first compilation puts the signature of
*> C8BREPU there, with a parameter PIC X(4). The prototype here describes
*> that parameter as PIC 9(8), and the flagging is asked for; the control
*> is the same program with the flagging declined.
*> Fails if the choice changes nothing: the difference is flagged in both
*> compilations or in neither.
*> The text does not say at which line of a prototype a difference is
*> reported, so the prototype is one line.
PROGRAM-ID. C8BREPU PROTOTYPE. DATA DIVISION. LINKAGE SECTION. 01 N PIC 9(8). PROCEDURE DIVISION USING N. END PROGRAM C8BREPU. *> <<
IDENTIFICATION DIVISION.
PROGRAM-ID. C8BREPA.
PROCEDURE DIVISION.
M1.
    DISPLAY "COMPILED"
    STOP RUN.
END PROGRAM C8BREPA.
