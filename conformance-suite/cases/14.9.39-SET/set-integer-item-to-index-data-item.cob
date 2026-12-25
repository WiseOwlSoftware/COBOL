*>--- conformance-case
*> id: set-integer-item-to-index-data-item
*> rules: [SR-14.9.39.3-4, 2014-SR-14.9.35.2-4, 2002-SR-14.8.35.2-4]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: set-integer-item-to-index-data-item-control
*> source-format: free
*>---
*> §2023:14.9.39.3 SR4 (§2014:14.9.35.2 SR4, §2002:14.8.35.2 SR4): "If
*> identifier-1 references a numeric data item, index-name-2 shall be specified."
*> K is numeric and XE is an index data item, which the format admits as
*> identifier-2.
*> Fails if any index operand is taken as the sender.
IDENTIFICATION DIVISION.
PROGRAM-ID. SETKXE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 T.
   05 E PIC X OCCURS 5 TIMES INDEXED BY IX.
01 XE USAGE INDEX.
01 G.
   05 K PIC 9 VALUE 0.
PROCEDURE DIVISION.
MAIN-P.
    SET IX TO 3
    SET XE TO IX
    SET K TO XE  *> <<
    DISPLAY G
    STOP RUN.
