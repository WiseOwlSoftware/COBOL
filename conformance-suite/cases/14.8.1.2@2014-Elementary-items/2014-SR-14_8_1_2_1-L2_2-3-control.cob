      *>--- conformance-case
      *> id: 2014-SR-14_8_1_2_1-L2_2-3-control
      *> rules: [2014-SR-14.8.1.2.1-L2.2, GR-14.8.2.3.2-L2.2]
      *> accept: {from: 2014}
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> The control of
      *> 2014-SR-14_8_1_2_1-L2_2-3:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DYN1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X DYNAMIC LENGTH.
       PROCEDURE DIVISION.
       MAIN.
           CALL "SDYN1" AS NESTED USING A
           DISPLAY "DONE"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SDYN1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 F PIC X DYNAMIC LENGTH.
       PROCEDURE DIVISION USING F.
       P.
           DISPLAY "IN"
           GOBACK.
       END PROGRAM SDYN1.
       END PROGRAM DYN1.
