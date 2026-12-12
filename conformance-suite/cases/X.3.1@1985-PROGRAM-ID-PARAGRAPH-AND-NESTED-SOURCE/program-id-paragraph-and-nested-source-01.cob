      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-X_3_1_2
      *> rules: [1985-FMT-X.3.1.2]
      *> accept: [85]
      *>---
      *> §1985:X.3.1.2 (THE PROGRAM-ID PARAGRAPH AND NESTED SOURCE
      *> PROGRAMS). An output test: the program must translate and run
      *> at 85 and DISPLAY exactly the lines its .out holds, the outcome
      *> the rule requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERPG.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "SUBA".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBA.
       PROCEDURE DIVISION.
       SUBA-PARA.
           CALL "SUBB".
           CALL "SUBB".
           EXIT PROGRAM.
       END PROGRAM SUBA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBB IS INITIAL COMMON PROGRAM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CTR PIC 9 VALUE 0.
       01  CTR-E PIC X.
       PROCEDURE DIVISION.
       SUBB-PARA.
           ADD 1 TO CTR.
           MOVE CTR TO CTR-E
           DISPLAY "SUBB CALL COUNT " CTR-E.
           EXIT PROGRAM.
       END PROGRAM SUBB.
       END PROGRAM OUTERPG.
      *>--- test
      *> id: 1985-GR-X_3_1_4-1
      *> rules: [1985-GR-X.3.1.4-1]
      *> accept: [85]
      *>---
      *> §1985:X.3.1.4 GR1 (THE PROGRAM-ID PARAGRAPH AND NESTED SOURCE
      *> PROGRAMS). An output test: the program must translate and run
      *> at 85 and DISPLAY exactly the lines its .out holds, the outcome
      *> the rule requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OUTER START".
           CALL "INNER".
           DISPLAY "OUTER END".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER.
       PROCEDURE DIVISION.
       INNER-PARA.
           DISPLAY "INNER RUNS".
           EXIT PROGRAM.
       END PROGRAM INNER.
       END PROGRAM OUTER.
      *>--- test
      *> id: 1985-SR-X_3_1_3-1
      *> rules: [1985-SR-X.3.1.3-1]
      *> portable: unverified
      *>---
      *> §1985:X.3.1.3 SR1 (THE PROGRAM-ID PARAGRAPH AND NESTED SOURCE
      *> PROGRAMS). A refusal: the rule forbids line 2 of the program
      *> below, and WiseOwl refuses it at 85 with COBOL2773 there; a
      *> compiler that accepts it fails. Placed from the audit's draft,
      *> confirmed by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BADNAME-.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "HELLO".
           STOP RUN.
      *>--- test
      *> id: g85_f26_01
      *> rules: [1985-SR-X.3.1.3-3]
      *> accept: [85]
      *>---
      *> §1985:X.3.1.3 SR3 - "The optional COMMON clause may be used
      *>   only if the program is contained within another program."
      *>   cite.py: OK  §1985:X.3.1.3 SR3
      *> The permitted form: G85F2601A is CONTAINED in G85F2601 and
      *> says IS COMMON PROGRAM. A compiler that rejects COMMON on a
      *> contained program fails here (rejects legal source).
      *> Supporting rules for the output (not witnessed rows):
      *>   §1985:X.3.1.4 GR2 "A common program is contained within
      *>   another program but may be called from programs other than
      *>   that containing it" (cite.py: OK) - so the sibling
      *>   G85F2601B may CALL G85F2601A;
      *>   §1985:X.5.4.4 GR2 "The program state of the called program
      *>   is not altered" (cite.py: OK) - A is not INITIAL, so its
      *>   counter keeps 1 between calls and shows 2 the second time.
      *> Derivation, by line: 1 OUTER CALLS A; 2 A RUNS 1 (first
      *> call, VALUE 0 + 1); 3 B CALLS A; 4 A RUNS 2 (common program
      *> reached from its sibling, state kept); 5 B BACK; 6 OUTER END.
      *> A compiler that ignores COMMON cannot resolve B's CALL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F2601.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OUTER CALLS A".
           CALL "G85F2601A".
           CALL "G85F2601B".
           DISPLAY "OUTER END".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F2601A IS COMMON PROGRAM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A-CNT PIC 9 VALUE 0.
       01  A-CNT-E PIC X.
       PROCEDURE DIVISION.
       A-PARA.
           ADD 1 TO A-CNT.
           MOVE A-CNT TO A-CNT-E
           DISPLAY "A RUNS " A-CNT-E.
           EXIT PROGRAM.
       END PROGRAM G85F2601A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F2601B.
       PROCEDURE DIVISION.
       B-PARA.
           DISPLAY "B CALLS A".
           CALL "G85F2601A".
           DISPLAY "B BACK".
           EXIT PROGRAM.
       END PROGRAM G85F2601B.
       END PROGRAM G85F2601.
