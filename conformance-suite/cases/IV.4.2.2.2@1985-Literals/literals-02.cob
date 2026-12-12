      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-SR-IV_4_2_2_2_3-L3_1
      *> rules: [1985-SR-IV.4.2.2.2.3-L3.1]
      *> portable: unverified
      *>---
      *> §1985:IV.4.2.2.2.3 SRL3.1 (Literals). A refusal: the rule
      *> forbids line 8 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL0844 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LITTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC 9(3) VALUE 5.
       PROCEDURE DIVISION.
       P1.
           ADD SPACE TO X.
           DISPLAY X.
           STOP RUN.
      *>--- test
      *> id: 1985-SR-IV_4_2_2_2_3-L3_2
      *> rules: [1985-SR-IV.4.2.2.2.3-L3.2]
      *> accept: [85]
      *>---
      *> §1985:IV.4.2.2.2.3 SRL3.2 (Literals). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBSALL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  NUM-ITEM PIC 9(4).
       01  NUM-ITEM-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE ALL "12" TO NUM-ITEM.
           MOVE NUM-ITEM TO NUM-ITEM-E
           DISPLAY NUM-ITEM-E.
           EXIT PROGRAM.
       END PROGRAM OBSALL.
      *>--- test
      *> id: 1985-SR-IV_4_2_2_2_3-L3_3
      *> rules: [1985-SR-IV.4.2.2.2.3-L3.3]
      *> accept: [85]
      *>---
      *> §1985:IV.4.2.2.2.3 SRL3.3 (Literals). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FIGALL.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X(3).
       01  B PIC X(3).
       PROCEDURE DIVISION.
       P1.
           MOVE ALL ZEROS TO A.
           MOVE ZEROS TO B.
           IF A = B DISPLAY "SAME" ELSE DISPLAY "DIFF".
           DISPLAY A.
           EXIT PROGRAM.
       END PROGRAM FIGALL.
      *>--- test
      *> id: 1985-SR-IV_4_2_2_2_3-p1
      *> rules: [1985-SR-IV.4.2.2.2.3-p1, 1985-SR-IV.4.2.2.2.3-p6]
      *> accept: [85]
      *>---
      *> §1985:IV.4.2.2.2.3 p1; §1985:IV.4.2.2.2.3 p6 (Literals). An
      *> output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-03.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * 1985-SR-IV.4.2.2.2.3-p1 and -p6: figurative constants are not
      * bounded by quotes; singular and plural are equivalent; ALL
      * and the word after it are two separate character-strings.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P16FIG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(4).
       01 B PIC X(4).
       01 N PIC 9(3) VALUE 5.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ZERO" TO A.
           DISPLAY "1[" A "]".
           MOVE ZERO TO A. MOVE ZEROS TO B.
           IF A = B DISPLAY "2=T" ELSE DISPLAY "2=F".
           MOVE ZEROES TO B.
           IF A = B DISPLAY "3=T" ELSE DISPLAY "3=F".
           MOVE SPACE TO A. MOVE SPACES TO B.
           IF A = B DISPLAY "4=T" ELSE DISPLAY "4=F".
           MOVE HIGH-VALUE TO A. MOVE HIGH-VALUES TO B.
           IF A = B DISPLAY "5=T" ELSE DISPLAY "5=F".
           MOVE LOW-VALUE TO A. MOVE LOW-VALUES TO B.
           IF A = B DISPLAY "6=T" ELSE DISPLAY "6=F".
           MOVE QUOTE TO A. MOVE QUOTES TO B.
           IF A = B DISPLAY "7=T" ELSE DISPLAY "7=F".
           DISPLAY "8[" B "]".
           MOVE ALL
                    SPACES TO A.
           MOVE ALL      "XY" TO B.
           DISPLAY "9[" A "][" B "]".
           IF N > ZEROS DISPLAY "10=T" ELSE DISPLAY "10=F".
           EXIT PROGRAM.
       END PROGRAM P16FIG.
