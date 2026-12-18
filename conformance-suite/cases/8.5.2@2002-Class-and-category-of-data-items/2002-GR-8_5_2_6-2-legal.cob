      *>--- conformance-case
      *> id: 2002-GR-8_5_2_6-2-legal
      *> rules: [2002-GR-8.5.2.6-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.2.6 GR2 (Class and category of data items and
      *> literals). An output test: the program must translate and run
      *> at 2002 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from the audit's draft,
      *> confirmed by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. GETIX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  F-TAB.
           05  F-ENT PIC X OCCURS 5 TIMES INDEXED BY FX.
       LINKAGE SECTION.
       01  N   PIC 9.
       01  RET USAGE INDEX.
       PROCEDURE DIVISION USING N RETURNING RET.
           SET FX TO N
           SET RET TO FX
           GOBACK.
       END FUNCTION GETIX.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION GETIX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T-DATA VALUE "ABCDE".
           05  T-ENT PIC X OCCURS 5 TIMES INDEXED BY IX.
       01  K   PIC 9 VALUE 3.
       PROCEDURE DIVISION.
           SET IX TO FUNCTION GETIX(K)
           DISPLAY T-ENT(IX)
           MOVE 5 TO K
           SET IX TO FUNCTION GETIX(K)
           DISPLAY T-ENT(IX)
           STOP RUN.
       END PROGRAM MAINP.
