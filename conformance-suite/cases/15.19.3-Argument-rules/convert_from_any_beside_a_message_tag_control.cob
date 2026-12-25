*>--- conformance-case
*> id: convert_from_any_beside_a_message_tag_control
*> rules: [AR-15.19.3-7]
*> accept: {from: 2023}
*> requires: [A.3-4]
*> source-format: free
*>---
*> §2023:15.19.3 AR7: "When the source-format is ANY, argument-1 shall be
*> of any usage, except index, message-tag, object reference, pointer,
*> function-pointer or program-pointer." AN is of usage display. The
*> control of message-tag-refused-convert-any, which writes the message tag
*> in the place of AN.
*> Fails if AN is refused.
IDENTIFICATION DIVISION.
PROGRAM-ID. MTCONVANY.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 T USAGE MESSAGE-TAG.
01 AN PIC X(2) VALUE "AB".
01 E PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    COMPUTE E = FUNCTION MOD(FUNCTION LENGTH(FUNCTION CONVERT(AN ANY ANUM HEX)) 2)
    DISPLAY "ODD DIGITS " E
    STOP RUN.
