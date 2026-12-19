      *>--- conformance-case
      *> id: SR-14_9_47_3-2
      *> rules: [SR-14.9.47.3-2]
      *> accept: {from: 2023}
      *> requires: [A.3-32, A.4.7]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.47.3 SR2 (UNLOCK statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UNLKTST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT UF ASSIGN TO "UNLKF.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD  UF.
       01  UREC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT UF
           MOVE "ALPHA" TO UREC
           WRITE UREC
           MOVE "BETA" TO UREC
           WRITE UREC
           CLOSE UF
           OPEN I-O UF
           READ UF
           DISPLAY UREC
           UNLOCK UF RECORDS
           READ UF
           DISPLAY UREC
           CLOSE UF
           STOP RUN.
