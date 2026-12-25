      *>--- conformance-case
      *> id: SR-13_18_18_3-3
      *> rules: [GR-13.18.27.4-1, GR-13.18.27.4-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:13.18.27.4 GR1: "All data-names subordinate to a global
      *> name are global names." GR2: a statement in a contained program
      *> "may reference that name without describing it again."
      *> TBL and CNT are global; ELT is subordinate to TBL. The contained
      *> program shows TBL (three occurrences, as CNT says), its length 3
      *> and ELT (2), which is B. Fails if a name is not found there or
      *> the DEPENDING ON item of the global table is not.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9 GLOBAL VALUE 3.
       01 TBL GLOBAL.
          05 ELT PIC X OCCURS 1 TO 5 DEPENDING ON CNT.
       PROCEDURE DIVISION.
           MOVE "ABC" TO TBL
           CALL "INNERP"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 LEN PIC 9.
       01  LEN-E PIC X.
       PROCEDURE DIVISION.
           MOVE FUNCTION LENGTH(TBL) TO LEN
           DISPLAY TBL
           MOVE LEN TO LEN-E
           DISPLAY LEN-E
           DISPLAY ELT(2)
           GOBACK.
       END PROGRAM INNERP.
       END PROGRAM OUTERP.
