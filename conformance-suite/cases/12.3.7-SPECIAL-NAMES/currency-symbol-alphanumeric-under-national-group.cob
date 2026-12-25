*>--- conformance-case
*> id: currency-symbol-alphanumeric-under-national-group
*> rules: [SR-12.3.7.3-28, 2002-SR-12.2.6.2-24, 2014-SR-12.3.6.2-28]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: currency-symbol-alphanumeric-under-national-group-control
*> source-format: free
*>---
*> 12.3.7.3 SR28 (2002 12.2.6.2 SR24, 2014 12.3.6.2 SR28): "If literal-7 is of class alphanumeric, the associated
*> currency symbol may be used only to define a numeric-edited item with usage display." The USAGE clause of the group
*> applies to G2 (13.18.60.4 GR1; 2002 13.16.58.3 GR1; 2014 13.18.60.3 GR1), so G2 is of usage national.
IDENTIFICATION DIVISION.
PROGRAM-ID. CURINHA.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CURRENCY SIGN IS "YEN" WITH PICTURE SYMBOL "Y".
DATA DIVISION.
WORKING-STORAGE SECTION.
01 G1 USAGE NATIONAL.
   02 G2 PIC Y99. *> <<
PROCEDURE DIVISION.
    STOP RUN.
