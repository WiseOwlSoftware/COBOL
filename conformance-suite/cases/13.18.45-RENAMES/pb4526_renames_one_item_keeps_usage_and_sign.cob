*>--- conformance-case
*> id: pb4526_renames_one_item_keeps_usage_and_sign
*> rules: [GR-13.18.45.4-1, 2014-GR-13.18.45.3-1, 2002-GR-13.16.43.3-1]
*> accept: {from: 2002}
*> requires: [A.3-23]
*> source-format: free
*>---
*> kb/Work PB4526, PB4613. Fails on the fault that record is of: 66 RENAMES of a single elementary item ignores its USAGE and
*> SIGN clause.
*> §2023:13.18.45.4 GR1, §2014:13.18.45.3 GR1, §2002:13.16.43.3 GR1: "When the THROUGH phrase is not specified, all of the data attributes of data-name-2
*> become the data attributes of data-name-1 and the storage area occupied by data-name-2 becomes the storage area occupied
*> by data-name-1." WS-RP is therefore `PIC S9(3)V99 PACKED-DECIMAL` and WS-RS is `PIC S9(3) SIGN TRAILING SEPARATE`, both
*> over the same storage. RS: read through WS-RS, the characters 045- are -45. S: after WS-RS has -35, the four characters
*> of WS-S are 035-, the sign behind the digits.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4526FN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 WS-REC.
   05 WS-P PIC S9(3)V99 PACKED-DECIMAL VALUE 12.34.
   05 WS-S PIC S9(3) SIGN IS TRAILING SEPARATE VALUE -45.
   05 WS-S-X REDEFINES WS-S PIC X(4).
66 WS-RP RENAMES WS-P.
66 WS-RS RENAMES WS-S.
01 WS-ED PIC -ZZ9.99.
PROCEDURE DIVISION.
    MOVE WS-RP TO WS-ED
    DISPLAY "RP " WS-ED
    ADD 1 TO WS-RP
    MOVE WS-P TO WS-ED
    DISPLAY "P  " WS-ED
    MOVE WS-RS TO WS-ED
    DISPLAY "RS " WS-ED
    ADD 10 TO WS-RS
    DISPLAY "S  [" WS-S-X "]"
    STOP RUN.
