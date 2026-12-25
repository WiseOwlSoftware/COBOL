      *>--- conformance-case
      *> id: property-with-no-get-added-to-control
      *> rules: [2002-SR-8.4.2.9.2-3, 2014-SR-8.4.2.9.2-3,
      *>    SR-8.4.3.9.3-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of property-with-no-get-added-to: the same program
      *> with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PRADDM-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PRADDC
           PROPERTY PV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE PRADDC.
       01 W PIC 9(3) VALUE 5.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE PRADDC "NEW" RETURNING O
           MOVE 7 TO PV OF O
           ADD 1 TO W
           IF W = 6
               DISPLAY "W IS 6"
           ELSE
               DISPLAY "W IS NOT 6"
           END-IF
           STOP RUN.
       END PROGRAM PRADDM-C.
       IDENTIFICATION DIVISION.
       CLASS-ID. PRADDC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PV PIC 9(3) VALUE 0 PROPERTY WITH NO GET.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS PRADDC.
