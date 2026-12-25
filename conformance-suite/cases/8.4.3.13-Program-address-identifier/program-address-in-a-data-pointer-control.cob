      *>--- conformance-case
      *> id: program-address-in-a-data-pointer-control
      *> rules: [GR-8.4.3.13.4-1, 2014-GR-8.4.2.13.3-1,
      *>    2002-GR-8.4.2.12.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of program-address-in-a-data-pointer: the same
      *> program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PADDRDPC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 DP USAGE POINTER.
       01 PP USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
       MAIN-P.
           SET DP TO NULL.
           SET PP TO NULL.
           SET PP TO ADDRESS OF PROGRAM "PADDRSB".
           IF PP NOT = NULL DISPLAY "SET" END-IF.
           STOP RUN.
       END PROGRAM PADDRDPC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PADDRSB.
       PROCEDURE DIVISION.
           GOBACK.
       END PROGRAM PADDRSB.
