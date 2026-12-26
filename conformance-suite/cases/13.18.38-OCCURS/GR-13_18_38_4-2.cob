      *>--- conformance-case
      *> id: GR-13_18_38_4-2
      *> rules: [GR-13.18.38.4-2, 2014-GR-13.18.38.3-2,
      *>    2014-GR-8.3.1.1.1-p2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.4 GR2 (OCCURS clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2014:8.3.1.1.1 p2 lists the types of user-defined words. IX is
      *> an index-name: the program declares and uses it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IXRNG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 ELT PIC X OCCURS 5 TIMES INDEXED BY IX.
       01 N PIC 99.
       01 CNT PIC 99 VALUE 0.
       01  N-E PIC Z9.
       01  CNT-E PIC Z9.
       PROCEDURE DIVISION.
           SET IX TO 5
           SET IX UP BY 5
           SET N TO IX
           MOVE N TO N-E
           DISPLAY N-E
           SET IX TO 1
           SET IX DOWN BY 5
           SET IX UP BY 7
           SET N TO IX
           MOVE N TO N-E
           DISPLAY N-E
           PERFORM VARYING IX FROM 1 BY 1 UNTIL IX > 5
              ADD 1 TO CNT
           END-PERFORM
           SET N TO IX
           MOVE N TO N-E
           DISPLAY N-E
           MOVE CNT TO CNT-E
           DISPLAY CNT-E
           STOP RUN.
