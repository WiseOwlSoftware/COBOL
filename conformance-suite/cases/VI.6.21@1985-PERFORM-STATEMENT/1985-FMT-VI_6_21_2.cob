      *>--- conformance-case
      *> id: 1985-FMT-VI_6_21_2
      *> rules: [1985-FMT-VI.6.21.2, 1985-GR-VI.6.21.4-6,
      *>    1985-GR-VI.6.21.4-10]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.21.2 (THE PERFORM STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> GR10c: "If the condition is true when the PERFORM statement is
      *> entered, and the TEST BEFORE phrase is specified or implied, no
      *> transfer to procedure-name-1 takes place". CNT is 3 where the
      *> phrase WITH TEST BEFORE is written, so NEVER is not displayed.
      *> Fails if the written phrase is taken for TEST AFTER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PERFT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77  CNT PIC 9 VALUE 0.
       77  N   PIC 9 VALUE 2.
       77  I   PIC 9 VALUE 0.
       77  J   PIC 9 VALUE 0.
       01  CNT-E PIC X.
       01  I-E PIC X.
       01  J-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM PA.
           PERFORM PA THRU PB.
           PERFORM PB THROUGH PC.
           PERFORM DISPLAY "INLINE" END-PERFORM.
           PERFORM 3 TIMES
               ADD 1 TO CNT
               MOVE CNT TO CNT-E
               DISPLAY "PASS " CNT-E
           END-PERFORM.
           PERFORM PC N TIMES.
           MOVE 0 TO CNT.
           PERFORM PD UNTIL CNT = 2.
           PERFORM PD WITH TEST AFTER UNTIL CNT > 1.
           PERFORM WITH TEST BEFORE UNTIL CNT > 1
               DISPLAY "NEVER"
           END-PERFORM.
           PERFORM PE VARYING I FROM 1 BY 1 UNTIL I > 2
               AFTER J FROM 3 BY -1 UNTIL J < 2.
           PERFORM WITH TEST AFTER VARYING I FROM 5 BY -2 UNTIL I = 1
               MOVE I TO I-E
               DISPLAY "V" I-E
           END-PERFORM.
           STOP RUN.
       PA.
           DISPLAY "A".
       PB.
           DISPLAY "B".
       PC.
           DISPLAY "C".
       PD.
           ADD 1 TO CNT.
           MOVE CNT TO CNT-E
           DISPLAY "D" CNT-E.
       PE.
           MOVE I TO I-E
           MOVE J TO J-E
           DISPLAY "E" I-E J-E.
