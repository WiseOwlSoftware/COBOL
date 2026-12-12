      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-X_2_3_3-1
      *> rules: [1985-GR-X.2.3.3-1]
      *> accept: [85]
      *>---
      *> §1985:X.2.3.3 GR1 (STRUCTURE). An output test: the program must
      *> translate and run at 85 and DISPLAY exactly the lines its .out
      *> holds, the outcome the rule requires. Placed from the audit's
      *> draft, confirmed by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. OUTER.
000300 PROCEDURE DIVISION.
000400 MAIN-PARA.
000500     DISPLAY "OUTER START".
000600     CALL "INNER".
000700     DISPLAY "OUTER END".
000800     EXIT PROGRAM.
000900 IDENTIFICATION DIVISION.
001000 PROGRAM-ID. INNER.
001100 PROCEDURE DIVISION.
001200 INNER-PARA.
001300     DISPLAY "INNER".
001400     EXIT PROGRAM.
001500 END PROGRAM INNER.
001600 END PROGRAM OUTER.
      *>--- test
      *> id: g85_f06_05
      *> rules: [1985-GR-X.2.3.3-2]
      *> accept: [85]
      *>---
      *> §1985:X.2.3.3 GR2 - the contained program G85F0605I is a
      *>   separate program: its own WS-LOCAL and its own paragraph
      *>   P-MAIN are distinct from the container's items of the same
      *>   names, yet it additionally references the container's
      *>   GLOBAL item WS-SHARED (§1985:X.4.6.4 GR2).
      *> A leg fails if the contained program sees the container's
      *> WS-LOCAL (INNER LOCAL=OUT-L), if its WS-LOCAL overwrites the
      *> container's (OUTER LOCAL=INN-L), or if WS-SHARED is not the
      *> one item both programs see (OUTER SHARED=OUTER).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F0605.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-SHARED GLOBAL PIC X(5) VALUE "OUTER".
       01  WS-LOCAL  PIC X(5) VALUE "OUT-L".
       PROCEDURE DIVISION.
       P-MAIN.
           CALL "G85F0605I".
           DISPLAY "OUTER SHARED=" WS-SHARED.
           DISPLAY "OUTER LOCAL=" WS-LOCAL.
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F0605I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-LOCAL  PIC X(5) VALUE "INN-L".
       PROCEDURE DIVISION.
       P-MAIN.
           DISPLAY "INNER SHARED=" WS-SHARED.
           DISPLAY "INNER LOCAL=" WS-LOCAL.
           MOVE "INNER" TO WS-SHARED.
           MOVE "CHG-L" TO WS-LOCAL.
           EXIT PROGRAM.
       END PROGRAM G85F0605I.
       END PROGRAM G85F0605.
      *>--- test
      *> id: 1985-GR-X_2_3_3-3
      *> rules: [1985-GR-X.2.3.3-3]
      *> accept: [85]
      *>---
      *> §1985:X.2.3.3 GR3 (STRUCTURE). An output test: the program must
      *> translate and run at 85 and DISPLAY exactly the lines its .out
      *> holds, the outcome the rule requires. Placed from the audit's
      *> draft, confirmed by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERP.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OUTER START".
           CALL "INNERP".
           DISPLAY "OUTER END".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERP.
       PROCEDURE DIVISION.
       INNER-PARA.
           DISPLAY "INNER".
           EXIT PROGRAM.
       END PROGRAM INNERP.
       END PROGRAM OUTERP.
      *>--- test
      *> id: 1985-SR-X_2_3_2-1
      *> rules: [1985-SR-X.2.3.2-1]
      *> portable: unverified
      *>---
      *> §1985:X.2.3.2 SR1 (STRUCTURE). A refusal: the rule forbids line
      *> 2 of the program below, and WiseOwl refuses it at 85 with
      *> COBOL2793 there; a compiler that accepts it fails. Placed from
      *> written and run by the triage of the drafts that did not match
      *> (a suspect draft corrected) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTER.
       PROCEDURE DIVISION.
       P1.
           CALL "INNER".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER.
       PROCEDURE DIVISION.
       P2.
           DISPLAY "INNER".
           EXIT PROGRAM.
       END PROGRAM INNER.
