*>--- conformance-case
*> id: property-two-levels-below-a-constant-record-control
*> rules: [SR-13.18.42.3-5, 2014-SR-13.18.42.2-5]
*> accept: {from: 2014}
*> source-format: free
*>---
*> The control of property-two-levels-below-a-constant-record: the same program
*> with the phrase WITH NO SET.
IDENTIFICATION DIVISION.
PROGRAM-ID. P7D2PRMC.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
END PROGRAM P7D2PRMC.
IDENTIFICATION DIVISION.
CLASS-ID. P7D2PRKC.
IDENTIFICATION DIVISION.
OBJECT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 C CONSTANT RECORD.
   05 G.
      10 K PIC 9 VALUE 1 PROPERTY WITH NO SET.
PROCEDURE DIVISION.
END OBJECT.
END CLASS P7D2PRKC.
