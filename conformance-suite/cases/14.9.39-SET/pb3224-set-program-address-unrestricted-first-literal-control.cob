*>--- conformance-case
*> id: pb3224-set-program-address-unrestricted-first-literal-control
*> rules: [SR-14.9.39.3-22, 2014-GR-13.18.60.3-24,
*>    2002-GR-8.4.2.12.3-3, 2014-GR-8.4.2.13.3-3, GR-8.4.3.13.4-3]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of
*> pb3224-set-program-address-unrestricted-first-literal:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3224X IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC X(2).
       PROCEDURE DIVISION USING L-X.
       END PROGRAM PB3224X.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3224Y IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC X(2).
       01 L-Y PIC X(2).
       PROCEDURE DIVISION USING L-X L-Y.
       END PROGRAM PB3224Y.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3224N2-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM PB3224X
           PROGRAM PB3224Y.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 RPT IS TYPEDEF USAGE PROGRAM-POINTER TO PB3224X.
       01 RP TYPE RPT.
       01 UPP USAGE PROGRAM-POINTER.
       01 NM PIC X(8) VALUE "PB3224Y".
       PROCEDURE DIVISION.
       MAIN-P.
           SET UPP RP TO ADDRESS OF PROGRAM PB3224X
           IF UPP = RP
               DISPLAY "SAME"
           ELSE
               DISPLAY "DIFFERENT"
           END-IF 
           STOP RUN.
       END PROGRAM PB3224N2-C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3224X.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC X(2).
       PROCEDURE DIVISION USING L-X.
           GOBACK.
       END PROGRAM PB3224X.
