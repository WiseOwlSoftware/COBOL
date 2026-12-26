*>--- conformance-case
*> id: picture-second-extended-sign-before-currency-control
*> rules: [SR-13.18.40.3-25]
*> accept: {from: 2023}
*> source-format: free
*>---
*> The control of picture-second-extended-sign-before-currency: the currency symbol stands second and F last. -12 is
*> edited into the two digit positions between the two literals of the NEGATIVE phrases.
IDENTIFICATION DIVISION.
PROGRAM-ID. PESCURC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC L$99F EDITING L FOR NEGATIVE IS "(" EDITING F FOR NEGATIVE IS ")".
PROCEDURE DIVISION.
MAIN-P.
    MOVE -12 TO A
    DISPLAY A
    STOP RUN.
