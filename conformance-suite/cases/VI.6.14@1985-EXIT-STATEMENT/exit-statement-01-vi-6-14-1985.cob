      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g85_f13_02
      *> rules: [1985-FMT-VI.6.14.2]
      *> accept: [85]
      *> main: yes
      *>---
      *> §1985:VI.6.14.2 - the general format of the EXIT statement is
      *> the bare word EXIT. The program uses it as the only sentence of
      *> two paragraphs (§1985:VI.6.14.3 SR1): one ends a PERFORM ... THRU
      *> range, the other is reached by falling through.
      *> Why each leg can fail: the program must translate at 85 (the
      *> format admitted); IN-P1 then AFTER-PERFORM shows the EXIT
      *> paragraph closed the PERFORM range and control came back;
      *> FELL-THROUGH shows control passed through the second EXIT
      *> paragraph into the next one (§1985:VI.6.14.4 GR1: no other
      *> effect on execution).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F1302.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  CNT PIC 9 VALUE 0.
       01  CNT-E PIC X.
       PROCEDURE DIVISION.
       P0.
           PERFORM P1 THRU P1-X.
           MOVE CNT TO CNT-E
           DISPLAY "AFTER-PERFORM CNT=" CNT-E.
       P2-X.
           EXIT.
       P3.
           DISPLAY "FELL-THROUGH".
           STOP RUN.
       P1.
           ADD 1 TO CNT.
           DISPLAY "IN-P1".
       P1-X.
           EXIT.
      *>--- test
      *> id: 1985-SR-VI_6_14_3-1
      *> rules: [1985-SR-VI.6.14.3-1]
      *> portable: unverified
      *>---
      *> §1985:VI.6.14.3 SR1 (THE EXIT STATEMENT). A refusal: the rule
      *> forbids line 15 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL2966 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXITT.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM P-START THRU P-END.
           DISPLAY "DONE".
           STOP RUN.
       P-START.
           DISPLAY "START".
       P-END.
           MOVE 1 TO N EXIT.
