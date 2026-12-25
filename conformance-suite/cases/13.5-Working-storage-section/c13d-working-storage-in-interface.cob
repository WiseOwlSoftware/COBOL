      *>--- conformance-case
      *> id: c13d-working-storage-in-interface
      *> rules: [SR-13.5.3-1, 2014-SR-13.5.2-1, 2002-SR-13.4.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13d-working-storage-in-interface-control
      *> source-format: fixed
      *>---
      *> §2023:13.5.3 SR1: the working-storage section shall not be
      *> specified within an interface definition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D572.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM C13D572.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. C13D572I.
<<     DATA DIVISION. WORKING-STORAGE SECTION. 01  X PIC 9.
       END INTERFACE C13D572I.
