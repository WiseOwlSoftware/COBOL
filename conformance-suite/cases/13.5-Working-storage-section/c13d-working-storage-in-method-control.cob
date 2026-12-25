      *>--- conformance-case
      *> id: c13d-working-storage-in-method-control
      *> rules: [SR-13.5.3-1, 2014-SR-13.5.2-1, 2002-SR-13.4.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of c13d-working-storage-in-method: the same
      *> program with the violation removed. It compiles and prints
      *> its line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D571C.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM C13D571C.
       IDENTIFICATION DIVISION.
       CLASS-ID. C13D571K.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  X PIC 9.
       PROCEDURE DIVISION.
           CONTINUE.
       END METHOD M1.
       END OBJECT.
       END CLASS C13D571K.
