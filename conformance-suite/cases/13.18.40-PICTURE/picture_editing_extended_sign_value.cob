*>--- conformance-case
*> id: picture_editing_extended_sign_value
*> rules: [GR-13.18.40.4-12, SR-13.18.63.3-3]
*> accept: {from: 2023}
*> source-format: free
*> portable: unverified
*>---
*> 13.18.63.3 SR3 admits a signed numeric literal for "a numeric-edited data item with a representation of a sign";
*> 13.18.40.4 GR12 makes the FOR NEGATIVE character-1 the '-' control, so A holds one as B does.
IDENTIFICATION DIVISION.
PROGRAM-ID. EXTVAL.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC T9.99 EDITING T FOR NEGATIVE IS "m" VALUE -1.5.
01 B PIC -9.99 VALUE -1.5.
PROCEDURE DIVISION.
    DISPLAY A " " B
    STOP RUN.
