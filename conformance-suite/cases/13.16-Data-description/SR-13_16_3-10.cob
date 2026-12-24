      *>--- conformance-case
      *> id: SR-13_16_3-10
      *> rules: [SR-13.16.3-10, 2014-SR-13.16.2-10]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The rule is §2014:13.16.2 SR10 at 2014.
      *> §2023:13.16.3 SR10 (Data description entry). An output test:
      *> the program must translate and run at 2014 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:14.9.39.4 GR2b) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALIDX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL-VALUES VALUE "AABBCCDD".
          05 ELEM PIC XX OCCURS 4 TIMES INDEXED BY IX.
       01 IDX-SAVE USAGE INDEX.
       01 PTR USAGE POINTER.
       PROCEDURE DIVISION.
           SET IX TO 3
           SET IDX-SAVE TO IX
           SET IX TO 1
           DISPLAY ELEM (IX)
           SET IX TO IDX-SAVE
           DISPLAY ELEM (IX)
           SET PTR TO NULL
           IF PTR = NULL
              DISPLAY "NULL"
           END-IF
           STOP RUN.
