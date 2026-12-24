      *>--- conformance-case
      *> id: 2002-SR-8_4_5_4-p3-control
      *> rules: [2002-SR-8.4.5.4-p3, 2014-SR-8.4.5.4-p3, SR-8.4.6.5-p3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2002-SR-8_4_5_4-p3: the two method prototypes
      *> of the interface have different names.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02C455C.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
       END PROGRAM S02C455C.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IFACE1.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. MTH1. PROCEDURE DIVISION. END METHOD MTH1.
       METHOD-ID. MTH2. PROCEDURE DIVISION. END METHOD MTH2.
       END INTERFACE IFACE1.
