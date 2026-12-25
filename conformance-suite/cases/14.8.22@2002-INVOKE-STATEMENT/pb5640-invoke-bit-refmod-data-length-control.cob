*>--- conformance-case
*> id: pb5640-invoke-bit-refmod-data-length-control
*> rules: [2002-SR-14.8.22.2-12, 2014-SR-14.9.22.2-12]
*> accept: [2002, 2014]
*> source-format: free
*>---
*> The control of
*> pb5640-invoke-bit-refmod-data-length:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5640B-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE.
       01 L PIC 9(2) VALUE 8.
       01 BG.
          05 B8 PIC 1(16) USAGE BIT.
       PROCEDURE DIVISION.
       MAIN.
           IF O NOT = NULL
               INVOKE O "TAKEB" USING B8(1:8)
           END-IF.
           DISPLAY "COMPILED".
           STOP RUN.
       END PROGRAM PB5640B-C.
