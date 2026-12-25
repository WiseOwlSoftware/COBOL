*>--- conformance-case
*> id: picture-editing-literal-alphanumeric-under-national-group
*> rules: [SR-13.18.40.3-9, GR-13.18.60.4-1]
*> flag: {kind: syntax, at: {from: 2023}, why: "the USAGE clause of the group and the literal stand in the source text"}
*> control: picture_editing_literal_inherited_national
*> source-format: free
*>---
*> 13.18.40.3 SR9: the subject is of usage national (13.18.60.4 GR1), so an alphanumeric literal-1 is refused.
*> Fails if the USAGE clause of the entry itself alone is looked at.
IDENTIFICATION DIVISION.
PROGRAM-ID. EDINHX.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 G1 USAGE NATIONAL.
   02 G2 PIC 9T9 EDITING T IS "::". *> <<
PROCEDURE DIVISION.
    MOVE 12 TO G2
    STOP RUN.
