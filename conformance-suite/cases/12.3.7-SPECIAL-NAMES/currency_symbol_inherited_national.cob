*>--- conformance-case
*> id: currency_symbol_inherited_national
*> rules: [SR-12.3.7.3-28, 2002-SR-12.2.6.2-24, 2014-SR-12.3.6.2-28]
*> accept: {from: 2002}
*> source-format: free
*> portable: unverified
*>---
*> A national currency string belongs to the picture of a national item. G2 is national through its group's USAGE
*> clause (13.18.60.4 GR1), as G3 is through its own.
IDENTIFICATION DIVISION.
PROGRAM-ID. CURINHN.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CURRENCY SIGN IS N"YEN" WITH PICTURE SYMBOL "Y".
DATA DIVISION.
WORKING-STORAGE SECTION.
01 G1 USAGE NATIONAL.
   02 G2 PIC Y99.
01 G3 PIC Y99 USAGE NATIONAL.
PROCEDURE DIVISION.
    MOVE 12 TO G2 G3
    DISPLAY G2 " " G3
    STOP RUN.
