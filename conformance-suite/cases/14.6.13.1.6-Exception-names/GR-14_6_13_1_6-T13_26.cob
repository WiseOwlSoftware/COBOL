      *>--- conformance-case
      *> id: GR-14_6_13_1_6-T13_26
      *> rules: [GR-14.6.13.1.6-T13.26]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.6.13.1.6. The category is fatal: the declarative
      *> completes and the run unit ends. An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds.
       >>TURN EC-EXTERNAL-DATA-MISMATCH CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. F0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D SECTION.
           USE AFTER EXCEPTION CONDITION EC-EXTERNAL-DATA-MISMATCH.
       D1.
           DISPLAY "H [" FUNCTION EXCEPTION-STATUS "]".
       END DECLARATIVES.
       M SECTION.
       M1.
           RAISE EXCEPTION EC-EXTERNAL-DATA-MISMATCH.
           DISPLAY "AFTER".
           STOP RUN.
