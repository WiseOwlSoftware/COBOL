*>--- conformance-case
*> id: validate_default_names_an_item_that_follows
*> rules: [GR-14.9.50.4-10, 2014-GR-14.9.46.3-10, 2002-GR-14.8.46.3-10]
*> flag: {kind: syntax, at: {from: 2002}, why: "The order of the DEFAULT clause and the description it names shows in the source text."}
*> control: validate_default_names_an_item_that_follows_control
*> requires: [A.4.14]
*> source-format: free
*>---
*> §2023:14.9.50.4 GR10 (§2014:14.9.46.3 GR10, §2002:14.8.46.3 GR10): the
*> operand shall not contain an item named in a DEFAULT clause subordinate to
*> it "unless that DEFAULT clause follows, within the subordinate items of
*> identifier-1, the description of the data item that the DEFAULT clause
*> references". The DEFAULT clause of A comes before the description of B.
IDENTIFICATION DIVISION.
PROGRAM-ID. VALDEFFW.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 REC.
   05 A PIC 9 DEFAULT B DESTINATION O.
   05 B PIC 9.
01 O PIC 9.
PROCEDURE DIVISION.
MAIN-P.
    MOVE "12" TO REC
    VALIDATE REC *> <<
    DISPLAY REC
    STOP RUN.
