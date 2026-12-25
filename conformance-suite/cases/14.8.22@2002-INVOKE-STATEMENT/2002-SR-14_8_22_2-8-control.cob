      *>--- conformance-case
      *> id: 2002-SR-14_8_22_2-8-control
      *> rules: [2002-SR-14.8.22.2-8, 2014-SR-14.9.22.2-8,
      *>    SR-14.9.23.3-8]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> 2002-SR-14_8_22_2-8:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INVTEST-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE.
       01 MNAME PIC 9(4) VALUE 1.
       01 MNAMEX PIC X(10) VALUE "M".
       PROCEDURE DIVISION.
           IF OBJ NOT = NULL INVOKE OBJ MNAMEX END-IF.
           DISPLAY "OK"
           STOP RUN.
