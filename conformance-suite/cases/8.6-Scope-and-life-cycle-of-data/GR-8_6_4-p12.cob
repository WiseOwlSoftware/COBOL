      *>--- conformance-case
      *> id: GR-8_6_4-p12
      *> rules: [GR-8.6.4-p12, GR-8.6.4-p2]
      *> accept: {from: 2023}
      *> requires: [A.4.4, A.4.5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.6.4 (Scope and life cycle of data). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2023 new-04 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2023:8.6.4: a variable-length item persists like any item
      *> of its section; its initial state is the FROM capacity, the
      *> VALUE length, or length zero without VALUE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D864V.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "D864W"
           CALL "D864W"
           CANCEL "D864W"
           CALL "D864W"
           STOP RUN.
       END PROGRAM D864V.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D864W.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC X OCCURS DYNAMIC CAPACITY IN CAP FROM 2.
       01 D PIC X DYNAMIC LENGTH VALUE "AB".
       01 CE PIC 9.
       01 LE PIC 9.
       LOCAL-STORAGE SECTION.
       01 LD PIC X DYNAMIC LENGTH VALUE "Q".
       PROCEDURE DIVISION.
       SUB-PARA.
           MOVE CAP TO CE
           MOVE FUNCTION LENGTH (D) TO LE
           DISPLAY "CAP=" CE " LEN=" LE " LD=" LD
           MOVE "Z" TO E (4)
           MOVE "ABCDE" TO D
           MOVE "LONG" TO LD
           GOBACK.
       END PROGRAM D864W.
