*>--- conformance-case
*> id: perform-varying-operand-after-from-alphanumeric
*> rules: [2002-SR-14.8.27.2-2, 2014-SR-14.9.27.2-2,
*>    SR-14.9.28.3-2]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: perform_varying_every_operand_numeric
*> source-format: free
*>---
*> §2023:14.9.28.3 SR2 (§2014:14.9.27.2 SR2, §2002:14.8.27.2 SR2): "Each identifier shall reference a numeric
*> elementary item described in the data division."
*> Identifier-6, X in the FROM phrase of the AFTER phrase, is alphanumeric.
IDENTIFICATION DIVISION.
PROGRAM-ID. PFVOP6.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N PIC 9 VALUE 0.
01 J PIC 9 VALUE 0.
01 M PIC 9 VALUE 1.
01 S PIC 9 VALUE 1.
01 X PIC X VALUE "1".
01 G.
   05 G1 PIC 9 VALUE 1.
01 C PIC 9 VALUE 0.
01 C-E PIC X.
PROCEDURE DIVISION.
MAIN-P.
    PERFORM P1 VARYING N FROM M BY S UNTIL N > 2 AFTER J FROM X BY S UNTIL J > 2  *> <<
    MOVE C TO C-E
    DISPLAY C-E
    STOP RUN.
P1.
    ADD 1 TO C.
