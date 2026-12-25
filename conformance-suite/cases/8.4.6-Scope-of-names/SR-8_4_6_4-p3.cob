      *>--- conformance-case
      *> id: SR-8_4_6_4-p3
      *> rules: [SR-8.4.6.4-p3, 2002-SR-8.4.5.3-p3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.4.6.4: an interface-name is referenced within its own
      *> interface definition.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IFSELF.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 O USAGE OBJECT REFERENCE IFSELF.
       PROCEDURE DIVISION USING O.
       END METHOD M1.
       END INTERFACE IFSELF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IFSMAIN.
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
       END PROGRAM IFSMAIN.
