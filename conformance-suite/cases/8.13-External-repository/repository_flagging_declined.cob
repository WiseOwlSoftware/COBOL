*>--- conformance-case
*> id: repository_flagging_declined
*> rules: [GR-8.13-p4, 2002-GR-8.13-p5, 2014-GR-8.13-p4]
*> accept: {from: 2002}
*> files: [C8BREPU.cbl]
*> compilations: ["C8BREPU.cbl update", "{self}"]
*> source-format: free
*>---
*> §2023:8.13 p4: "The implementor shall provide a mechanism that allows
*> the user to specify whether to flag differences in prototypes and
*> definitions in the compilation group from the information in the
*> external repository." The first compilation puts the signature of
*> C8BREPU there, with a parameter PIC X(4). The prototype here describes
*> that parameter as PIC 9(8), and the flagging is declined.
*> The control of repository_flagging_asked_for.
PROGRAM-ID. C8BREPU PROTOTYPE. DATA DIVISION. LINKAGE SECTION. 01 N PIC 9(8). PROCEDURE DIVISION USING N. END PROGRAM C8BREPU. *> <<
IDENTIFICATION DIVISION.
PROGRAM-ID. C8BREPL.
PROCEDURE DIVISION.
M1.
    DISPLAY "COMPILED"
    STOP RUN.
END PROGRAM C8BREPL.
