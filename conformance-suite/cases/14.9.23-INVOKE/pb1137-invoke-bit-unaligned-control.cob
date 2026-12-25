*>--- conformance-case
*> id: pb1137-invoke-bit-unaligned-control
*> rules: [SR-14.9.23.3-12, 2014-SR-14.9.22.2-12, 2002-SR-14.8.22.2-12]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of
*> pb1137-invoke-bit-unaligned:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1137N3-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1137N3K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE PB1137N3K.
       01 BG.
          05 B1 PIC 1(8) USAGE BIT.
          05 B2 PIC 1(7) USAGE BIT.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB1137N3K "NEW" RETURNING O.
           INVOKE O "TAKEB" USING B2.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM PB1137N3-C.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1137N3K INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. TAKEB.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LB PIC 1(7) USAGE BIT.
       PROCEDURE DIVISION USING LB.
           CONTINUE.
       END METHOD TAKEB.
       END OBJECT.
       END CLASS PB1137N3K.
