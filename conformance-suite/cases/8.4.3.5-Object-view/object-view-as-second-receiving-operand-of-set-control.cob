      *>--- conformance-case
      *> id: object-view-as-second-receiving-operand-of-set-control
      *> rules: [2002-SR-8.4.2.5.2-2, 2014-SR-8.4.2.5.2-2,
      *>    SR-8.4.3.5.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of object-view-as-second-receiving-operand-of-set:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OVSETM-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS OVSETC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V USAGE OBJECT REFERENCE.
       01 U USAGE OBJECT REFERENCE.
       01 D USAGE OBJECT REFERENCE OVSETC.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE OVSETC "NEW" RETURNING D
           SET V U TO D
           IF U = D AND V = D
               DISPLAY "BOTH"
           ELSE
               DISPLAY "NOT BOTH"
           END-IF
           STOP RUN.
       END PROGRAM OVSETM-C.
       IDENTIFICATION DIVISION.
       CLASS-ID. OVSETC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS OVSETC.
