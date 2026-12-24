*>--- conformance-case
*> id: pb4526_renames_one_item_keeps_usage_and_sign
*> rules: [GR-13.18.45.4-1, 2014-GR-13.18.45.3-1]
*> accept: {from: 2014}
*> requires: [A.3-23]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB4526, PB4613. Fails on the fault that record is of: 66 RENAMES of a single elementary item ignores its USAGE and
*> SIGN clause.
*> §2023:13.18.45.4 rule 1 (2014, 2023): "When the THROUGH phrase is not specified, all of the data attributes of data-name-2
*> become the data attributes of data-name-1 and the storage area occupied by data-name-2 becomes the storage area occupied
*> by data-name-1." WS-RP is therefore `PIC S9(3)V99 PACKED-DECIMAL` and WS-RS is `PIC S9(3) SIGN TRAILING SEPARATE`, both
*> over the same storage.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4526FN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 WS-REC.
   05 WS-P PIC S9(3)V99 PACKED-DECIMAL VALUE 12.34.
   05 WS-S PIC S9(3) SIGN IS TRAILING SEPARATE VALUE -45.
66 WS-RP RENAMES WS-P.
66 WS-RS RENAMES WS-S.
01 WS-ED PIC -ZZ9.99.
PROCEDURE DIVISION.
    MOVE WS-RP TO WS-ED
    DISPLAY "RP " WS-ED
    ADD 1 TO WS-RP
    MOVE WS-P TO WS-ED
    DISPLAY "P  " WS-ED
    DISPLAY "RS [" WS-RS "]"
    ADD 10 TO WS-RS
    DISPLAY "S  [" WS-S "]"
    STOP RUN.
