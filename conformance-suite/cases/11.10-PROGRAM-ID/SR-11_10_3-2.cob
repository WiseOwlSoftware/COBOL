      *>--- conformance-case
      *> id: SR-11_10_3-2
      *> rules: [SR-11.10.3-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:11.10.3 SR2 (PROGRAM-ID paragraph). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:11.10.3 SR2) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERPGM AS "OUTERPGM".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-VAL PIC 9(2) VALUE 5.
       01  WS-VAL-E PIC Z9.
       PROCEDURE DIVISION.
           DISPLAY "OUTER START"
           CALL "INNERPGM" USING WS-VAL
           MOVE WS-VAL TO WS-VAL-E
           DISPLAY "OUTER VAL " WS-VAL-E
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERPGM.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-VAL PIC 9(2).
       PROCEDURE DIVISION USING LK-VAL.
           DISPLAY "INNER CALLED"
           ADD 10 TO LK-VAL
           GOBACK.
       END PROGRAM INNERPGM.
       END PROGRAM OUTERPGM.
