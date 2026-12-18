      *>--- conformance-case
      *> id: 2002-GR-15_1-6
      *> rules: [2002-GR-15.1-6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.1 GR6 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PICK-IDX.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LTBL.
          05 LELT PIC X OCCURS 5 TIMES INDEXED BY LIX.
       01 RESULT USAGE INDEX.
       PROCEDURE DIVISION USING LTBL RETURNING RESULT.
           SET LIX TO 3
           SET RESULT TO LIX
           GOBACK.
       END FUNCTION PICK-IDX.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PICK-IDX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 ELT PIC X OCCURS 5 TIMES INDEXED BY IX.
       PROCEDURE DIVISION.
           MOVE "ABCDE" TO TBL
           SET IX TO 1
           SET IX TO FUNCTION PICK-IDX(TBL)
           DISPLAY ELT(IX)
           STOP RUN.
       END PROGRAM MAINP.
