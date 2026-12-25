*>--- conformance-case
*> id: display-message-tag-operand
*> rules: [SR-14.9.11.3-1]
*> flag: {kind: syntax, at: {from: 2023}}
*> control: display_message_tag_operand_control
*> requires: [A.3-4]
*> source-format: free
*>---
*> §2023:14.9.11.3 SR1: "Identifier-1 shall not reference a data item of class message-tag, object, or pointer."
*> MT is a data item of class message-tag, and nothing else in the statement is wrong. The program that has it is
*> not called. Fails if the marked line is accepted in silence.
IDENTIFICATION DIVISION.
PROGRAM-ID. DSPMTM.
PROCEDURE DIVISION.
    DISPLAY "DISPLAY MESSAGE-TAG"
    GOBACK.
END PROGRAM DSPMTM.
IDENTIFICATION DIVISION.
PROGRAM-ID. DSPMTS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N PIC X(8).
01 MT USAGE MESSAGE-TAG.
PROCEDURE DIVISION.
P1.
    DISPLAY MT. *> <<
END PROGRAM DSPMTS.
