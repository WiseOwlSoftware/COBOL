      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-XVI_1_1-p1
      *> rules: [1985-GR-XVI.1.1-p1, 1985-GR-XVI.1.4.2-p1, 1985-GR-XVI.1.4.2-p2]
      *> accept: [85]
      *>---
      *> §1985:XVI.1.1 p1; §1985:XVI.1.4.2 p1; §1985:XVI.1.4.2 p2
      *> (INTRODUCTION TO THE SEGMENTATION MODULE). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-19.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * s-19 p07: the fixed portion (1985 XVI.1.4.2 p1, p2). With
      * SEGMENT-LIMIT IS 10, SECTION 5 is fixed permanent and
      * SECTION 20 fixed overlayable; each is always made available
      * in its last used state, also after independent SECTION 60
      * has run. Expect: P-INIT O-INIT I-INIT P-ALT O-ALT I-INIT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S19P07.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. X.
       OBJECT-COMPUTER. X SEGMENT-LIMIT IS 10.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       M-1.
           PERFORM PERM-SEC.
           PERFORM OVL-SEC.
           PERFORM IND-SEC.
           PERFORM PERM-SEC.
           PERFORM OVL-SEC.
           PERFORM IND-SEC.
           EXIT PROGRAM.
       PERM-SEC SECTION 5.
       PS.
           GO TO PN.
       PN.
           DISPLAY "P-INIT".
           ALTER PS TO PROCEED TO PA.
           GO TO PX.
       PA.
           DISPLAY "P-ALT".
       PX.
           EXIT.
       OVL-SEC SECTION 20.
       OS.
           GO TO ON1.
       ON1.
           DISPLAY "O-INIT".
           ALTER OS TO PROCEED TO OA.
           GO TO OX.
       OA.
           DISPLAY "O-ALT".
       OX.
           EXIT.
       IND-SEC SECTION 60.
       IS1.
           GO TO IN1.
       IN1.
           DISPLAY "I-INIT".
           ALTER IS1 TO PROCEED TO IA.
           GO TO IX.
       IA.
           DISPLAY "I-ALT".
       IX.
           EXIT.
       END PROGRAM S19P07.
      *>--- test
      *> id: 1985-GR-XVI_1_3-p1
      *> rules: [1985-GR-XVI.1.3-p1]
      *> accept: [85]
      *>---
      *> §1985:XVI.1.3 p1 (INTRODUCTION TO THE SEGMENTATION MODULE). An
      *> output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-19.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * s-19 p06: segmentation reaches procedures only (1985 XVI.1.3
      * p1). Each explicit entry to independent SECTION 60 resets its
      * ALTERed GO TO (INITIAL each time) but the WORKING-STORAGE item
      * it adds to keeps counting (CNT 1, CNT 2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S19P06.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  CNT PIC 9 VALUE 0.
       01  TRIP PIC 9 VALUE 0.
       01  CNT-E PIC X.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       M-1.
           GO TO SW.
       M-BACK.
           ADD 1 TO TRIP.
           IF TRIP < 2 GO TO SW.
           EXIT PROGRAM.
       IND-SEC SECTION 60.
       SW.
           GO TO NORM.
       NORM.
           ADD 1 TO CNT.
           MOVE CNT TO CNT-E
           DISPLAY "INITIAL CNT " CNT-E.
           ALTER SW TO PROCEED TO ALT.
           GO TO M-BACK.
       ALT.
           ADD 1 TO CNT.
           MOVE CNT TO CNT-E
           DISPLAY "ALTERED CNT " CNT-E.
           GO TO M-BACK.
       END PROGRAM S19P06.
      *>--- test
      *> id: pb5924-seg-control-transfers-85
      *> rules: [1985-GR-XVI.1.6-p1]
      *> accept: [85]
      *>---
      *> kb/Work PB5924. §1985:XVI.1.6 (cite.py: OK): "the implementor must provide control transfers to maintain the logical flow specified in the source program"
      *> Sections of intermixed fixed and independent segments run in their physical (logical) order,
      *> and GO TO between independent segments keeps that flow.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEGFLOW.
       PROCEDURE DIVISION.
       S0 SECTION.
       P0.
           DISPLAY "S0".
       S60 SECTION 60.
       P60.
           DISPLAY "S60".
       S10 SECTION 10.
       P10.
           DISPLAY "S10".
       S70 SECTION 70.
       P70A.
           DISPLAY "S70A".
           GO TO P80B.
       P70B.
           DISPLAY "S70B".
       S20 SECTION 20.
       P20.
           DISPLAY "S20".
           EXIT PROGRAM.
       S80 SECTION 80.
       P80A.
           DISPLAY "S80A".
       P80B.
           DISPLAY "S80B".
           GO TO P70B.
       END PROGRAM SEGFLOW.
      *>--- test
      *> id: pb5924-seg-controls-operate-85
      *> rules: [1985-GR-XVI.1.6-p1]
      *> accept: [85]
      *>---
      *> kb/Work PB5924. §1985:XVI.1.6 (cite.py: OK): "The implementor must also provide all controls necessary for a segment to operate whenever the segment is used"
      *> Independent segments operate every time they are used: an iterated PERFORM THRU, a PERFORM
      *> and a GO TO of a paragraph that is not the first of its section.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEGOPR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       01  N-E PIC X.
       PROCEDURE DIVISION.
       MAIN SECTION.
       M1.
           PERFORM I1 THRU I2 3 TIMES.
           PERFORM J2.
           GO TO J3.
       M2.
           MOVE N TO N-E
           DISPLAY "END " N-E.
           EXIT PROGRAM.
       IND SECTION 55.
       I1.
           ADD 1 TO N.
           MOVE N TO N-E
           DISPLAY "I1 " N-E.
       I2.
           MOVE N TO N-E
           DISPLAY "I2 " N-E.
       IND2 SECTION 77.
       J1.
           DISPLAY "J1".
       J2.
           DISPLAY "J2".
       J3.
           DISPLAY "J3".
           GO TO M2.
       END PROGRAM SEGOPR.
