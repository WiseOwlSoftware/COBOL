      *>--- conformance-case
      *> id: SR-13_16_3-14
      *> rules: [SR-13.16.3-14]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.16.3 SR14 (Data description entry). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TYPECHK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NUM-T TYPEDEF PIC 9(3).
       01 TBL.
          05 ELT TYPE NUM-T OCCURS 3 TIMES.
       01 V TYPE NUM-T VALUE 12.
       01 LEN PIC 99.
       01  LEN-E PIC Z9.
       PROCEDURE DIVISION.
           MOVE 1 TO ELT (1)
           MOVE 7 TO ELT (2)
           MOVE 3 TO ELT (3)
           DISPLAY ELT (2)
           DISPLAY TBL
           DISPLAY V
           MOVE FUNCTION LENGTH (TBL) TO LEN
           MOVE LEN TO LEN-E
           DISPLAY LEN-E
           STOP RUN.
