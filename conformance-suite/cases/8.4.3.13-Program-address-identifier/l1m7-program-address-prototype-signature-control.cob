*>--- conformance-case
*> id: l1m7-program-address-prototype-signature-control
*> rules: [GR-8.4.3.13.4-3, 2014-GR-8.4.2.13.3-3,
*>    2002-GR-8.4.2.12.3-3]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of l1m7-program-address-prototype-signature: RP is
*> restricted to the prototype whose address it takes.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1M7PCA IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC X(2).
       PROCEDURE DIVISION USING L-X.
       END PROGRAM L1M7PCA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1M7PCB IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC X(2).
       01 L-Y PIC X(2).
       PROCEDURE DIVISION USING L-X L-Y.
       END PROGRAM L1M7PCB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1M7PCM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM L1M7PCA
           PROGRAM L1M7PCB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 RPT IS TYPEDEF USAGE PROGRAM-POINTER TO L1M7PCA.
       01 RP TYPE RPT.
       PROCEDURE DIVISION.
       MAIN-P.
           SET RP TO ADDRESS OF PROGRAM L1M7PCA
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM L1M7PCM.
