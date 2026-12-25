*>--- conformance-case
*> id: perform-varying-second-after-from-alphanumeric
*> rules: [SR-14.9.28.3-2, 2014-SR-14.9.27.2-2, 2002-SR-14.8.27.2-2]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: perform-varying-second-after-from-alphanumeric-control
*> source-format: free
*>---
*> §2023:14.9.28.3 SR2 (§2014:14.9.27.2 SR2, §2002:14.8.27.2 SR2): "Each identifier shall reference a numeric elementary
*> item described in the data division." The general format repeats the AFTER phrase. Every operand of VARYING and of the
*> first AFTER phrase is numeric; X in the FROM phrase of the second AFTER phrase is alphanumeric.
*> Fails if the operands of the first AFTER phrase alone are checked.
IDENTIFICATION DIVISION.
PROGRAM-ID. PFVSA2.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N PIC 9 VALUE 0.
01 J PIC 9 VALUE 0.
01 K PIC 9 VALUE 0.
01 M PIC 9 VALUE 1.
01 X PIC X VALUE "1".
01 C PIC 9 VALUE 0.
01 C-E PIC X.
PROCEDURE DIVISION.
MAIN-P.
    PERFORM P1 VARYING N FROM M BY 1 UNTIL N > 2 AFTER J FROM M BY 1 UNTIL J > 2 AFTER K FROM X BY 1 UNTIL K > 2  *> <<
    MOVE C TO C-E
    DISPLAY C-E
    STOP RUN.
P1.
    ADD 1 TO C.
