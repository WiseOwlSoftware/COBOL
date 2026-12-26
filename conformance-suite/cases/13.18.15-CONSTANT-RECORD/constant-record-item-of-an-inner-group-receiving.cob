*>--- conformance-case
*> id: constant-record-item-of-an-inner-group-receiving
*> rules: [SR-13.18.15.3-2, 2014-SR-13.18.15.2-2]
*> flag: {kind: syntax, at: {from: 2014}}
*> control: constant-record-item-of-an-inner-group-receiving-control
*> source-format: free
*>---
*> §2023:13.18.15.3 SR2 (§2014:13.18.15.2 SR2): "Neither the data item
*> described by the subject of the entry nor any data item subordinate to the
*> subject of the entry shall be specified as a receiving data item."
*> CN is subordinate to CG, which is subordinate to the constant record CR.
*> Accepted by a compiler that looks only at the group directly above CN.
IDENTIFICATION DIVISION.
PROGRAM-ID. R3BCRI.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 CR CONSTANT RECORD.
    05 CG.
        10 CN PIC 9(4) VALUE 7.
01 W PIC 9(4) VALUE 1.
PROCEDURE DIVISION.
MAIN-P.
    MOVE W TO CN *> <<
    IF W = 7 DISPLAY "SEVEN" ELSE DISPLAY "NOT SEVEN" END-IF
    STOP RUN.
