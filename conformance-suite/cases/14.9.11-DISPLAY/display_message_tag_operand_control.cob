*>--- conformance-case
*> id: display_message_tag_operand_control
*> rules: [SR-14.9.11.3-1]
*> accept: {from: 2023}
*> requires: [A.3-4]
*> source-format: free
*>---
*> §2023:14.9.11.3 SR1: "Identifier-1 shall not reference a data item of class message-tag, object, or pointer."
*> The control of display-message-tag-operand: the operand is of class alphanumeric.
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
01 N PIC X(8) VALUE "ABC".
01 MT USAGE MESSAGE-TAG.
PROCEDURE DIVISION.
P1.
    DISPLAY N. *> <<
END PROGRAM DSPMTS.
