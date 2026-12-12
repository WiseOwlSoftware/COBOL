      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-X_2_4_2-1
      *> rules: [1985-GR-X.2.4.2-1]
      *> accept: [85]
      *>---
      *> §1985:X.2.4.2 GR1 (INITIAL STATE OF A PROGRAM). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPGM.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "SUBPGM".
           EXIT PROGRAM.
       END PROGRAM MAINPGM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPGM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-FLAG PIC X(7) VALUE "INITIAL".
       PROCEDURE DIVISION.
       SUB-PARA.
           DISPLAY W-FLAG.
           MOVE "CHANGED" TO W-FLAG.
           EXIT PROGRAM.
       END PROGRAM SUBPGM.
      *>--- test
      *> id: g85_f02_02
      *> rules: [1985-GR-X.2.4.2-1, 1985-GR-X.2.4.2-3]
      *> accept: [85]
      *>---
      *> §1985:X.2.4.2 GR1 - first call of G85F02NI shows its VALUEs
      *> (NI INIT 1); the second call is not initial (NI USED 2).
      *> §1985:X.2.4.2 GR3 - G85F02IA is INITIAL: every call shows its
      *> VALUEs (IA INIT 1, three times). A carried value fails a leg.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F0202.
       PROCEDURE DIVISION.
       P-MAIN.
           CALL "G85F02NI".
           CALL "G85F02NI".
           CALL "G85F02IA".
           CALL "G85F02IA".
           CALL "G85F02IA".
           EXIT PROGRAM.
       END PROGRAM G85F0202.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F02NI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TXT PIC X(4) VALUE "INIT".
       01  N   PIC 9 VALUE 0.
       01  N-E PIC X.
       PROCEDURE DIVISION.
       P-NI.
           ADD 1 TO N.
           MOVE N TO N-E
           DISPLAY "NI " TXT " " N-E.
           MOVE "USED" TO TXT.
           EXIT PROGRAM.
       END PROGRAM G85F02NI.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F02IA IS INITIAL PROGRAM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TXT PIC X(4) VALUE "INIT".
       01  N   PIC 9 VALUE 0.
       01  N-E PIC X.
       PROCEDURE DIVISION.
       P-IA.
           ADD 1 TO N.
           MOVE N TO N-E
           DISPLAY "IA " TXT " " N-E.
           MOVE "USED" TO TXT.
           EXIT PROGRAM.
       END PROGRAM G85F02IA.
      *>--- test
      *> id: 1985-GR-X_2_4_2-3
      *> rules: [1985-GR-X.2.4.2-3]
      *> accept: [85]
      *>---
      *> §1985:X.2.4.2 GR3 (INITIAL STATE OF A PROGRAM). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       PROCEDURE DIVISION.
       P1.
           CALL "SUBPROG".
           CALL "SUBPROG".
           EXIT PROGRAM.
       END PROGRAM MAINPROG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG IS INITIAL PROGRAM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9 VALUE 0.
       01  CNT-E PIC X.
       PROCEDURE DIVISION.
       P1.
           ADD 1 TO CNT.
           MOVE CNT TO CNT-E
           DISPLAY CNT-E.
           EXIT PROGRAM.
       END PROGRAM SUBPROG.
