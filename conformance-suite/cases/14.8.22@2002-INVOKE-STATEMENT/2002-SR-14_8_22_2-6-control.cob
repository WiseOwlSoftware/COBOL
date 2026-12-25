      *>--- conformance-case
      *> id: 2002-SR-14_8_22_2-6-control
      *> rules: [2002-SR-14.8.22.2-6, 2014-SR-14.9.22.2-6,
      *>    SR-14.9.23.3-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> 2002-SR-14_8_22_2-6:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INVK6-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  OBJ USAGE OBJECT REFERENCE.
       01  X   PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
           IF OBJ NOT = NULL INVOKE OBJ "M" USING X END-IF.
           DISPLAY "OK"
           STOP RUN.
