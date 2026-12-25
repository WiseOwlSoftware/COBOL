*>--- conformance-case
*> id: pb856-inspect-identifier1-bit-group-control
*> rules: [SR-14.9.22.3-1, 2014-SR-14.9.21.2-1,
*>    2002-SR-14.8.21.2-1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of pb856-inspect-identifier1-bit-group: G is an
*> elementary boolean item of usage display.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB856NBGC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G PIC 1(4) VALUE B"1010".
       01 CT PIC 9(3) VALUE 0.
       01 CT-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN.
           INSPECT G TALLYING CT FOR ALL B"1"
           MOVE CT TO CT-E
           DISPLAY CT-E
           STOP RUN.
