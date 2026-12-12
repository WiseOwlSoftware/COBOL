      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-IV_4_2_2_1_3_2-p1
      *> rules: [1985-GR-IV.4.2.2.1.3.2-p1]
      *> accept: [85]
      *>---
      *> §1985:IV.4.2.2.1.3.2 p1 (Reserved Words). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-03.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * 1985-GR-IV.4.2.2.1.3.2-p1: optional words may be written or
      * omitted with no effect on the semantics.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P08OPT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PICTURE IS 9(3) VALUE IS 12.
       01 B PICTURE 9(3) VALUE 7.
       01 C PIC 9(3) USAGE IS DISPLAY.
       01  C-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF A IS GREATER THAN B DISPLAY "1=T" ELSE DISPLAY "1=F".
           IF A GREATER B DISPLAY "2=T" ELSE DISPLAY "2=F".
           IF A IS NOT LESS THAN B DISPLAY "3=T" ELSE DISPLAY "3=F".
           IF A NOT LESS B DISPLAY "4=T" ELSE DISPLAY "4=F".
           IF A IS NUMERIC DISPLAY "5=T" ELSE DISPLAY "5=F".
           IF A NUMERIC DISPLAY "6=T" ELSE DISPLAY "6=F".
           ADD A B GIVING C.
           MOVE C TO C-E
           DISPLAY "C=" C-E.
           GO TO P-END.
       P-END.
           EXIT PROGRAM.
       END PROGRAM P08OPT.
      *>--- test
      *> id: 1985-SR-IV_4_2_2_1_3_1-2
      *> rules: [1985-SR-IV.4.2.2.1.3.1-2]
      *> accept: [85]
      *>---
      *> §1985:IV.4.2.2.1.3.1 SR2 (Reserved Words). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. SPCHAR.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 77  A  PIC 99 VALUE 3.
000600 77  B  PIC 99 VALUE 4.
000700 77  C  PIC 99 VALUE 0.
       01  C-E PIC Z9.
000800 PROCEDURE DIVISION.
000900 MAIN-PARA.
001000     COMPUTE C = (A + B) * 2 - 4 / 2 ** 1.
           MOVE C TO C-E
001100     DISPLAY C-E.
001200     IF C > 10 DISPLAY "GT".
001300     IF C = 12 DISPLAY "EQ".
001400     IF C < 13 DISPLAY "LT".
001500     EXIT PROGRAM.
       END PROGRAM SPCHAR.
