*>--- conformance-case
*> id: pb658-numval-numeric-edited-argument-control
*> rules: [AR-15.67.3-1, 2014-AR-15.62.2-1, 2002-AR-15.54.2-1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of pb658-numval-numeric-edited-argument: the same program with an alphanumeric item of the same content.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB658NEG1K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ED PIC XXX.
       01 R PIC 9(4).
       01 E PIC ZZZ9.
       PROCEDURE DIVISION.
           MOVE " 25" TO ED
           COMPUTE R = FUNCTION NUMVAL(ED)
           MOVE R TO E
           DISPLAY E
           STOP RUN.
