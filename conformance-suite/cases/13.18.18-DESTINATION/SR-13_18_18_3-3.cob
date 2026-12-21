      *>--- conformance-case
      *> id: SR-13_18_18_3-3
      *> rules: [SR-13.18.18.3-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:13.18.18.3 SR3 (DESTINATION clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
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
