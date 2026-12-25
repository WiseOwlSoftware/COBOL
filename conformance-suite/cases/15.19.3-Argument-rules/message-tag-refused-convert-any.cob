*>--- conformance-case
*> id: message-tag-refused-convert-any
*> rules: [AR-15.19.3-7]
*> flag: {kind: syntax, at: {from: 2023},
*>    why: "The argument rule states the number, class, category or
*>    type of an argument, and SR8 of the function-identifier sends
*>    to it"}
*> control: convert_from_any_beside_a_message_tag_control
*> requires: [A.3-4]
*> source-format: free
*>---
*> §2023:15.19.3 AR7: "When the source-format is ANY, argument-1 shall be
*> of any usage, except index, message-tag, object reference, pointer,
*> function-pointer or program-pointer." T is of usage message-tag (kb/Work
*> PB4740).
IDENTIFICATION DIVISION.
PROGRAM-ID. MTCONVANY.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 T USAGE MESSAGE-TAG.
01 AN PIC X(2) VALUE "AB".
01 E PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    COMPUTE E = FUNCTION MOD(FUNCTION LENGTH(FUNCTION CONVERT(T ANY ANUM HEX)) 2) *> <<
    DISPLAY "ODD DIGITS " E
    STOP RUN.
