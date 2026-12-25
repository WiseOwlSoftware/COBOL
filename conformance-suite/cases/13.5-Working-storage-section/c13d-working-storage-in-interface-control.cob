      *>--- conformance-case
      *> id: c13d-working-storage-in-interface-control
      *> rules: [SR-13.5.3-1, 2014-SR-13.5.2-1, 2002-SR-13.4.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of c13d-working-storage-in-interface: the same
      *> program with the violation removed. It compiles and prints
      *> its line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D572C.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM C13D572C.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. C13D572I.
       END INTERFACE C13D572I.
