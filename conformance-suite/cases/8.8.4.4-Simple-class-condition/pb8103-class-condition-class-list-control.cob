      *>--- conformance-case
      *> id: pb8103-class-condition-class-list-control
      *> rules: [SR-8.8.4.4.3-1, 2002-SR-8.8.4.1.3.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> The control of
      *> pb8103-class-condition-class-list:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8103T-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN.
           IF P = NULL DISPLAY "Y" END-IF
           STOP RUN.
