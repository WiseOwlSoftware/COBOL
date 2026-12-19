      *>--- conformance-case
      *> id: SR-13_18_33_3-1
      *> rules: [SR-13.18.33.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.33.3 SR1 (Level-number). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:13.18.33.3 SR1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LVLNUM2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
          05 FLD-A PIC X(2) VALUE "AB".
             88 AB-SET VALUE "AB".
          05 FLD-B PIC 9 VALUE 7.
       77 CNT PIC 9(2) VALUE 5.
       01  CNT-E PIC Z9.
       PROCEDURE DIVISION.
           DISPLAY REC
           IF AB-SET
               DISPLAY "SET"
           END-IF
           MOVE CNT TO CNT-E
           DISPLAY CNT-E
           STOP RUN.
