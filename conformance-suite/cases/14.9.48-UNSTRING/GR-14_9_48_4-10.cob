      *>--- conformance-case
      *> id: GR-14_9_48_4-10
      *> rules: [GR-14.9.48.4-10, GR-14.9.48.4-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:14.9.48.4 GR10 (UNSTRING statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UNSDEL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SRC PIC X(9) VALUE "AB**CD*EF".
       01 R1 PIC X(4).
       01 R2 PIC X(4).
       01 R3 PIC X(4).
       01 D1 PIC X(2).
       01 D2 PIC X(2).
       01 CNT PIC 9(2) VALUE 0.
       01  CNT-E PIC Z9.
       PROCEDURE DIVISION.
           UNSTRING SRC DELIMITED BY "**" OR "*"
               INTO R1 DELIMITER IN D1
                    R2 DELIMITER IN D2
                    R3
               TALLYING IN CNT
           END-UNSTRING
           DISPLAY "[" R1 "][" R2 "][" R3 "]"
           DISPLAY "[" D1 "][" D2 "]"
           MOVE CNT TO CNT-E
           DISPLAY CNT-E
           STOP RUN.
