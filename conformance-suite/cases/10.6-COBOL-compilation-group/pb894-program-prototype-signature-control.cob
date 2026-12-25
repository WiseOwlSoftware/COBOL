*>--- conformance-case
*> id: pb894-program-prototype-signature-control
*> rules: [SR-10.6.2-2, SR-13.7.3-2, 2014-SR-10.6.2-2, 2014-SR-13.7.2-2,
*>    2002-SR-10.5.2-2]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of pb894-program-prototype-signature:
*> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PGNSK IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-N PIC 9(4).
       PROCEDURE DIVISION USING L-N.
       END PROGRAM PGNSK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PGNSK.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-N PIC 9(4).
       PROCEDURE DIVISION USING L-N.
       P-MAIN.
           GOBACK.
       END PROGRAM PGNSK.
