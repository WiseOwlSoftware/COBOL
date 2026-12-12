      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-VI_6_6_2
      *> rules: [1985-FMT-VI.6.6.2]
      *> accept: [85]
      *>---
      *> §1985:VI.6.6.2 (THE ADD STATEMENT). An output test: the program
      *> must translate and run at 85 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADDTO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 2.
       01 B PIC 99 VALUE 10.
       01 C PIC 99 VALUE 20.
       01 X PIC 9 VALUE 0.
       01 Y PIC 9 VALUE 0.
       01 G1.
          05 P PIC 99 VALUE 3.
          05 Q PIC 99 VALUE 2.
          05 W PIC 99 VALUE 1.
       01 G2.
          05 P PIC 99 VALUE 10.
          05 Q PIC 99 VALUE 30.
          05 V PIC 99 VALUE 7.
       01  B-E PIC Z9.
       01  C-E PIC Z9.
       01  X-E PIC X.
       01  Y-E PIC X.
       PROCEDURE DIVISION.
       P1.
           ADD A 1.5 TO B C ROUNDED
               ON SIZE ERROR DISPLAY "SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "NO SIZE ERROR"
           END-ADD.
           MOVE B TO B-E
           MOVE C TO C-E
           DISPLAY B-E " " C-E.
           ADD 95 TO B C
               ON SIZE ERROR DISPLAY "SIZE ERROR".
           MOVE B TO B-E
           MOVE C TO C-E
           DISPLAY B-E " " C-E.
           ADD 2 TO 3 GIVING X.
           ADD 1 3 GIVING Y.
           MOVE X TO X-E
           DISPLAY X-E.
           MOVE Y TO Y-E
           DISPLAY Y-E.
           ADD A 2.5 TO 3 GIVING X Y ROUNDED
               NOT ON SIZE ERROR DISPLAY "GIVING OK"
           END-ADD.
           MOVE X TO X-E
           MOVE Y TO Y-E
           DISPLAY X-E " " Y-E.
           ADD CORRESPONDING G1 TO G2 ROUNDED
               ON SIZE ERROR DISPLAY "SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "CORR OK"
           END-ADD.
           DISPLAY G2.
           ADD CORR G1 TO G2.
           DISPLAY G2.
           EXIT PROGRAM.
       END PROGRAM ADDTO.
      *>--- test
      *> id: g85_bf14_03
      *> rules: [1985-GR-VI.6.6.4-1, 1985-GR-VI.6.6.4-2, 1985-GR-VI.6.6.4-4]
      *> accept: [85]
      *>---
      *> §1985:VI.6.6.4 GR1 - format 1: the operands before TO are summed
      *> once into a temporary, which is added to each identifier-2 left to
      *> right. L1 (09 16) fails if C is re-read after it is updated (D
      *> would get 22); L2 if the second receiver is skipped.
      *> §1985:VI.6.6.4 GR2 - format 2: the sum is stored as the new content
      *> of each identifier-3. L3 fails if C (before GIVING) changes or a
      *> receiver differs; L4 if a numeric edited receiver is not filled;
      *> L5 if D, both an operand and a receiver, is stored before the sum
      *> is formed for X.
      *> §1985:VI.6.6.4 GR4 - enough places are carried so as not to lose
      *> significant digits: L6/L7 fail if the carry out of .75+.75 is lost
      *> (0.50); L8 if .004+.006 loses its third decimal before the sum (0.00);
      *> L9 if the 18th digit of a 17-digit sum is lost.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF1403.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 1.
       01 B PIC 9 VALUE 2.
       01 C PIC 99 VALUE 3.
       01 D PIC 99 VALUE 10.
       01 X PIC 99 VALUE 0.
       01 Y PIC 99 VALUE 0.
       01 ED PIC ZZ9.
       01 F1 PIC V99 VALUE .75.
       01 F2 PIC V99 VALUE .75.
       01 F3 PIC 9V99 VALUE 0.
       01 F4 PIC 9V99 VALUE 0.
       01 H1 PIC V999 VALUE .004.
       01 H2 PIC V999 VALUE .006.
       01 H PIC 9V99 VALUE 0.
       01 G1 PIC 9(17) VALUE 99999999999999999.
       01 G2 PIC 9(17) VALUE 99999999999999999.
       01 G3 PIC 9(18) VALUE 0.
       01 EV PIC 9.99.
       01  C-E PIC Z9.
       01  D-E PIC Z9.
       01  X-E PIC Z9.
       01  Y-E PIC Z9.
       01  G3-E PIC ZZZZZZZZZZZZZZZZZ9.
       PROCEDURE DIVISION.
       P1.
           ADD A B C TO C D.
           MOVE C TO C-E
           MOVE D TO D-E
           DISPLAY "L1 " C-E " " D-E.
           ADD 5 TO X Y.
           MOVE X TO X-E
           MOVE Y TO Y-E
           DISPLAY "L2 " X-E " " Y-E.
           ADD A B TO C GIVING X Y.
           MOVE X TO X-E
           MOVE Y TO Y-E
           MOVE C TO C-E
           DISPLAY "L3 " X-E " " Y-E " " C-E.
           ADD 4 5 TO 6 GIVING ED.
           DISPLAY "L4 " ED.
           ADD A B TO D GIVING D X.
           MOVE D TO D-E
           MOVE X TO X-E
           DISPLAY "L5 " D-E " " X-E.
           ADD F1 TO F2 GIVING F3.
           MOVE F3 TO EV.
           DISPLAY "L6 " EV.
           ADD F1 F2 TO F4.
           MOVE F4 TO EV.
           DISPLAY "L7 " EV.
           ADD H1 H2 TO H.
           MOVE H TO EV.
           DISPLAY "L8 " EV.
           ADD G1 TO G2 GIVING G3.
           MOVE G3 TO G3-E
           DISPLAY "L9 " G3-E.
           EXIT PROGRAM.
       END PROGRAM G85BF1403.
      *>--- test
      *> id: pb5814_add_corresponding_subscript_once_85
      *> rules: [1985-GR-VI.6.6.4-3]
      *> accept: [85]
      *>---
      *> kb/Work PB5814 - §1985:VI.6.6.4 GR3 (THE ADD STATEMENT, format 3):
      *> "data items in identifier-1 are added to and stored in
      *> corresponding data items in identifier-2". The ADD rules state no
      *> exception to the general sentence of §1985:IV.4.3.8 as amended:
      *> "any subscripting and reference modification are evaluated only
      *> once as the first operation of the execution of that statement",
      *> so R (I OF B) is identified once, at the start (D-CORR85; MOVE
      *> CORRESPONDING alone is per pair, §1985:VI.6.19.4 GR1).
      *> TBL holds R(1) = I 1, J 5 and R(2) = I 0, J 7; I OF B starts at 1.
      *> The pair I result stores into I OF B, the subscript of the group
      *> operand R (I OF B): pair I makes I OF B 2, and pair J still reads
      *> R(1), J 5: B is "25". Identified afresh per pair (the defect),
      *> pair J would read R(2), J 7, and print "27".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5185B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TBL.
           05  R OCCURS 2 TIMES.
               10  I  PIC 9.
               10  J  PIC 9.
       01  B.
           05  I  PIC 9.
           05  J  PIC 9.
       PROCEDURE DIVISION.
       P1.
           MOVE "1507" TO TBL.
           MOVE 1 TO I OF B.
           MOVE 0 TO J OF B.
           ADD CORRESPONDING R (I OF B) TO B.
           DISPLAY B.
           EXIT PROGRAM.
       END PROGRAM PB5185B.
      *>--- test
      *> id: 1985-GR-VI_6_6_4-5
      *> rules: [1985-GR-VI.6.6.4-5]
      *> accept: [85]
      *>---
      *> §1985:VI.6.6.4 GR5 (THE ADD STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the triage of the drafts that did not
      *> match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADDGR5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77  A PIC 9V99 VALUE 1.25.
       01  B-GROUP.
           05  B PIC 99V9 VALUE 10.0.
       01  C-GROUP.
           05  C PIC 9 VALUE 9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           ADD A TO B ROUNDED.
           DISPLAY B-GROUP.
           ADD 1 TO C ON SIZE ERROR DISPLAY "SIZE ERROR".
           DISPLAY C-GROUP.
           EXIT PROGRAM.
       END PROGRAM ADDGR5.
      *>--- test
      *> id: 1985-SR-VI_6_6_3-3
      *> rules: [1985-SR-VI.6.6.3-3]
      *> portable: unverified
      *>---
      *> §1985:VI.6.6.3 SR3 (THE ADD STATEMENT). A refusal: the rule
      *> forbids line 11 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL0805 there; a compiler that accepts it fails.
      *> Placed from written and run by the 1985 audit's drafts pass (a
      *> draft that mismatched on an older build, re-run to MATCH with
      *> its expectation unchanged, witnesses-85g) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. ADDCMP.
000300 ENVIRONMENT DIVISION.
000400 DATA DIVISION.
000500 WORKING-STORAGE SECTION.
000600 01  A PIC 9(10) VALUE 1.
000700 01  B PIC V9(9) VALUE 0.
000800 01  C PIC 9(9) VALUE 1.
000900 PROCEDURE DIVISION.
001000 P1.
001100     ADD A TO B.
001200     STOP RUN.
      *>--- test
      *> id: g85_bf04_06
      *> rules: [1985-SR-VI.6.6.3-4]
      *> accept: [85]
      *>---
      *> §1985:VI.6.6.3 SR4 - CORR is an abbreviation for CORRESPONDING
      * ADD CORR and ADD CORRESPONDING must be accepted at 85 and do the
      * same thing (format 3, VI.6.6.4 GR3): A and B pair (both
      * elementary numeric); Z does not (G1's Z is alphanumeric,
      * VI.6.4.3 GR2) and stays 7. CORR: A=10+1=11, B=20+2=22.
      * CORRESPONDING then adds again: A=21, B=42. A compiler that
      * refused CORR fails to translate; one that read CORR as anything
      * else answers other numbers.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF0406.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
           05 A PIC 9(3) VALUE 10.
           05 B PIC 9(3) VALUE 20.
           05 Z PIC X(3) VALUE "ZZZ".
       01 G2.
           05 A PIC 9(3) VALUE 1.
           05 B PIC 9(3) VALUE 2.
           05 Z PIC 9(3) VALUE 7.
       01  A-E1 PIC ZZ9.
       01  B-E1 PIC ZZ9.
       01  Z-E1 PIC ZZ9.
       PROCEDURE DIVISION.
       P1.
           ADD CORR G1 TO G2.
           MOVE A OF G2 TO A-E1
           MOVE B OF G2 TO B-E1
           MOVE Z OF G2 TO Z-E1
           DISPLAY "CORR A=" A-E1 " B=" B-E1 " Z=" Z-E1.
           ADD CORRESPONDING G1 TO G2.
           MOVE A OF G2 TO A-E1
           MOVE B OF G2 TO B-E1
           MOVE Z OF G2 TO Z-E1
           DISPLAY "CORRESPONDING A=" A-E1 " B=" B-E1
               " Z=" Z-E1.
           EXIT PROGRAM.
       END PROGRAM G85BF0406.
