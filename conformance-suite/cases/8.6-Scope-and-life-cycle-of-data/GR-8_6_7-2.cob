      *>--- conformance-case
      *> id: GR-8_6_7-2
      *> rules: [GR-8.6.7-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.6.7 GR2 (Scope and life cycle of data). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G-OUT GLOBAL PIC X(5) VALUE "OUTER".
       PROCEDURE DIVISION.
           CALL "MIDP"
           DISPLAY G-OUT
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MIDP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G-MID GLOBAL PIC X(3) VALUE "MID".
       PROCEDURE DIVISION.
           DISPLAY G-OUT
           CALL "INNP"
           DISPLAY G-MID
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNP.
       PROCEDURE DIVISION.
           DISPLAY G-OUT " " G-MID
           MOVE "CHG" TO G-MID
           MOVE "INNER" TO G-OUT
           GOBACK.
       END PROGRAM INNP.
       END PROGRAM MIDP.
       END PROGRAM OUTERP.
