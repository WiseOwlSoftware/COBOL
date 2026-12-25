      *>--- conformance-case
      *> id: 1985-GR-X_5_3_4-5
      *> rules: [1985-GR-X.5.3.4-5, 1985-GR-X.5.3.4-1,
      *>    1985-GR-X.2.4.2-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:X.5.3.4 GR5 (THE CANCEL STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> GR1: the literal "identifies the program to be cancelled".
      *> SUBC, which the CANCEL statement does not name, keeps its
      *> count: 3 at the last call. Fails if CANCEL cancels every
      *> called program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPGM.
       PROCEDURE DIVISION.
       P-MAIN.
           CALL "SUBA".
           CALL "SUBA".
           CALL "SUBB".
           CALL "SUBA".
           STOP RUN.
       END PROGRAM MAINPGM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  CNT PIC 9 VALUE 0.
       01  CNT-E PIC X.
       PROCEDURE DIVISION.
       P-A.
           ADD 1 TO CNT.
           MOVE CNT TO CNT-E
           DISPLAY "A CNT=" CNT-E.
           CALL "SUBC".
       P-A-EXIT.
           EXIT PROGRAM.
       END PROGRAM SUBA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBB.
       PROCEDURE DIVISION.
       P-B.
           CANCEL "SUBA".
           DISPLAY "B CANCELLED A".
       P-B-EXIT.
           EXIT PROGRAM.
       END PROGRAM SUBB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  CNT PIC 9 VALUE 0.
       01  CNT-E PIC X.
       PROCEDURE DIVISION.
       P-C.
           ADD 1 TO CNT.
           MOVE CNT TO CNT-E
           DISPLAY "C CNT=" CNT-E.
       P-C-EXIT.
           EXIT PROGRAM.
       END PROGRAM SUBC.
