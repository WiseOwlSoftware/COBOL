      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g85_f02_01
      *> rules: [1985-SR-II.6.4.1.2-1, 1985-SR-II.6.4.1.2-2]
      *> accept: [85]
      *>---
      *> §1985:II.6.4.1.2 SR1 - G85F0201 and its contained G85F02IN
      *> each call the separately compiled G85F02SC (SEP 1, SEP 2).
      *> §1985:II.6.4.1.2 SR2 - G85F0201 calls its directly contained
      *> G85F02IN (INNER 1). A refusal or a missing line fails a leg.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F0201.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WHO PIC X(5) VALUE "MAIN ".
       PROCEDURE DIVISION.
       P-MAIN.
           DISPLAY "MAIN START".
           CALL "G85F02SC" USING WHO.
           CALL "G85F02IN".
           DISPLAY "MAIN END".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F02IN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WHO PIC X(5) VALUE "INNER".
       01  N   PIC 9 VALUE 0.
       01  N-E PIC X.
       PROCEDURE DIVISION.
       P-IN.
           ADD 1 TO N.
           MOVE N TO N-E
           DISPLAY "INNER " N-E.
           CALL "G85F02SC" USING WHO.
           EXIT PROGRAM.
       END PROGRAM G85F02IN.
       END PROGRAM G85F0201.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F02SC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N   PIC 9 VALUE 0.
       01  N-E PIC X.
       LINKAGE SECTION.
       01  CALLER PIC X(5).
       PROCEDURE DIVISION USING CALLER.
       P-SC.
           ADD 1 TO N.
           MOVE N TO N-E
           DISPLAY "SEP " N-E " FROM " CALLER.
           EXIT PROGRAM.
       END PROGRAM G85F02SC.
      *>--- test
      *> id: 1985-SR-II_6_4_1_2-3
      *> rules: [1985-SR-II.6.4.1.2-3]
      *> accept: [85]
      *>---
      *> §1985:II.6.4.1.2 SR3 (Transfer of Control). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "CALLER".
           DISPLAY "OUTER DONE".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CALLER.
       PROCEDURE DIVISION.
       C-PARA.
           DISPLAY "CALLER START".
           CALL "COMPROG".
           DISPLAY "CALLER END".
           EXIT PROGRAM.
       END PROGRAM CALLER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COMPROG IS COMMON PROGRAM.
       PROCEDURE DIVISION.
       P-PARA.
           DISPLAY "COMPROG RAN".
           EXIT PROGRAM.
       END PROGRAM COMPROG.
       END PROGRAM OUTER.
