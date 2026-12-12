      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-VI_5_15_4-1
      *> rules: [1985-GR-VI.5.15.4-1]
      *> accept: [85]
      *>---
      *> §1985:VI.5.15.4 GR1 (THE VALUE CLAUSE). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALTST.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-JUST PIC X(5) JUSTIFIED RIGHT VALUE "AB".
       01  W-EDIT PIC ZZ9.99 VALUE " 12.50".
       PROCEDURE DIVISION.
       P1.
           DISPLAY "[" W-JUST "]".
           DISPLAY "[" W-EDIT "]".
           EXIT PROGRAM.
       END PROGRAM VALTST.
      *>--- test
      *> id: pb942-thru-range-one-finding-at-85
      *> rules: [1985-GR-VI.5.15.4-1]
      *> portable: unverified
      *>---
      *> kb/Work PB942. §1985:VI.5.15.4 GR1b: for an alphanumeric item
      *> "all literals in the VALUE clause must be nonnumeric literals",
      *> so both endpoints of 1 THRU 9 break the rule. The range is one
      *> value specification of §1985:VI.5.15.2 Format 2 (literal-2
      *> THRU literal-3), so the clause draws ONE COBOL1657 naming both
      *> endpoints, never one per endpoint at the same position.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB942R.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(3).
          88 XR VALUE 1 THRU 9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
      *>--- test
      *> id: g85_bf08_03
      *> rules: [1985-GR-VI.5.15.5-1]
      *> accept: [85]
      *>---
      *> §1985:VI.5.15.5 GR1 - "In a condition-name entry, the VALUE
      *> clause is required. The VALUE clause and the condition-name
      *> itself are the only two clauses permitted in the entry. The
      *> characteristics of a condition-name are implicitly those of its
      *> conditional variable." (level-2 Nucleus text, legal at 85.)
      *> Each 88 entry here is exactly level, name and VALUE. Its
      *> characteristics are its variable's, observed two ways:
      *> SET ... TO TRUE places the literal "according to the rules of
      *> the VALUE clause" (§1985:VI.6.23.4 GR7), i.e. with the
      *> variable's PICTURE: VALUE 7 into PIC 999 gives N=[007]; VALUE
      *> "A" into PIC X(3) gives X=[A  ]. The condition test compares
      *> "the same as those specified for relation conditions"
      *> (§1985:VI.6.3.1.3), i.e. by the variable's class: numerically
      *> for PIC 999 (007 equals 7: N7-T; 15 lies in 10 THRU 20: NR-T
      *> and N7-F) and for PIC S99 (-3 equals -3: S-T; +3 does not: S-F),
      *> and as alphanumeric with space padding for PIC X(3) (X-T).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF0803.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-N PIC 999.
           88  N-SEVEN VALUE 7.
           88  N-RANGE VALUE 10 THRU 20.
       01  WS-S PIC S99.
           88  S-NEG VALUE -3.
       01  WS-X PIC X(3).
           88  X-A VALUE "A".
       01  WS-N-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET N-SEVEN TO TRUE.
           MOVE WS-N TO WS-N-E
           DISPLAY "N=[" WS-N-E "]".
           IF N-SEVEN DISPLAY "N7-T" ELSE DISPLAY "N7-F".
           MOVE 15 TO WS-N.
           IF N-RANGE DISPLAY "NR-T" ELSE DISPLAY "NR-F".
           IF N-SEVEN DISPLAY "N7-T" ELSE DISPLAY "N7-F".
           MOVE -3 TO WS-S.
           IF S-NEG DISPLAY "S-T" ELSE DISPLAY "S-F".
           MOVE 3 TO WS-S.
           IF S-NEG DISPLAY "S-T" ELSE DISPLAY "S-F".
           SET X-A TO TRUE.
           DISPLAY "X=[" WS-X "]".
           IF X-A DISPLAY "X-T" ELSE DISPLAY "X-F".
           EXIT PROGRAM.
       END PROGRAM G85BF0803.
      *>--- test
      *> id: 1985-GR-VI_5_15_5-2
      *> rules: [1985-GR-VI.5.15.5-2]
      *> portable: unverified
      *>---
      *> §1985:VI.5.15.5 GR2 (THE VALUE CLAUSE). A refusal: the rule
      *> forbids line 6 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL2961 there; a compiler that accepts it fails.
      *> Placed from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALTHRU.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-NUM PIC 99 VALUE 5.
           88  IN-RANGE VALUE 9 THRU 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF IN-RANGE
               DISPLAY "IN RANGE"
           ELSE
               DISPLAY "OUT OF RANGE".
           MOVE 10 TO WS-NUM.
           IF IN-RANGE
               DISPLAY "IN RANGE"
           ELSE
               DISPLAY "OUT OF RANGE".
           STOP RUN.
      *>--- test
      *> id: 1985-GR-VI_5_15_6-1
      *> rules: [1985-GR-VI.5.15.6-1]
      *> accept: [85]
      *>---
      *> §1985:VI.5.15.6 GR1 (THE VALUE CLAUSE). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALTEST.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A PIC X(5) VALUE "HELLO".
       01  WS-N PIC 9(3) VALUE 42.
       01  WS-N-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY WS-A.
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E.
           EXIT PROGRAM.
       END PROGRAM VALTEST.
      *>--- test
      *> id: 1985-GR-VI_5_15_6-3
      *> rules: [1985-GR-VI.5.15.6-3]
      *> accept: [85]
      *>---
      *> 1985:VI.5.15.6 GR3 (THE VALUE CLAUSE): "the group area is
      *> initialized without consideration for the individual
      *> elementary or group items contained within this group".
      *> kb/Work PB5851: a REDEFINES ANYWHERE UNDER THE GROUP LOST THE
      *> WHOLE VALUE - G1 PRINTED SPACES, G2 0000, AND ONE PAIR A LEVEL
      *> DOWN (G3) LOST IT FOR THE MEMBERS THAT TAKE NO PART IN THE
      *> REDEFINITION TOO. GR2 BARS A VALUE ONLY IN AN ENTRY THAT
      *> CONTAINS A REDEFINES CLAUSE OR IS SUBORDINATE TO ONE; EACH
      *> GROUP BELOW CONTAINS NEITHER (ITS SUBORDINATE DOES), SO EACH
      *> IS LEGAL 1985 SOURCE. EVERY MEMBER IS WHAT ITS OWN
      *> DESCRIPTION MAKES OF THE AREA'S CHARACTERS UNDER IT, AND A
      *> REDEFINING MEMBER READS THE SAME POSITIONS AS ITS TARGET.
      *> G4 IS THE FIGURATIVE FORM: ZEROS FILL THE WHOLE AREA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GV85R.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1 VALUE "ABCD".
          05 A1 PIC X(4).
          05 B1 REDEFINES A1 PIC X(4).
       01 G2 VALUE "1234".
          05 N2 PIC 9(4).
          05 X2 REDEFINES N2 PIC X(4).
       01 G3 VALUE "AB12CD".
          05 H3.
             10 A3 PIC X(2).
             10 B3 REDEFINES A3 PIC 9(2).
          05 N3 PIC 9(2).
          05 C3 PIC X(2).
       01 G4 VALUE ZEROS.
          05 A4 PIC X(2).
          05 N4 REDEFINES A4 PIC 99.
          05 C4 PIC X(2).
       01  N2-E PIC ZZZ9.
       01  N3-E PIC Z9.
       01  N4-E PIC Z9.
       PROCEDURE DIVISION.
       P0.
           DISPLAY "G1=[" G1 "] B1=[" B1 "]".
           MOVE N2 TO N2-E
           DISPLAY "G2=[" G2 "] N2=[" N2-E "] X2=[" X2 "]".
           MOVE N3 TO N3-E
           DISPLAY "G3=[" G3 "] A3=[" A3 "] N3=[" N3-E "] C3=[" C3 "]".
           MOVE N4 TO N4-E
           DISPLAY "G4=[" G4 "] N4=[" N4-E "] C4=[" C4 "]".
           EXIT PROGRAM.
       END PROGRAM GV85R.
      *>--- test
      *> id: g85_f11_01
      *> rules: [1985-GR-VI.5.15.6-4]
      *> accept: [85]
      *>---
      *> §1985:VI.5.15.6 GR4 - group VALUE beside USAGE IS DISPLAY.
      *> GR4: "The VALUE clause must not be specified for a group item
      *> containing items subordinate to it with descriptions including
      *> JUSTIFIED, SYNCHRONIZED or USAGE (other than USAGE IS
      *> DISPLAY)." The parenthesis grants the form: a group VALUE over
      *> subordinates that state USAGE IS DISPLAY (G1, and G2/G3 whose
      *> subordinate group states it). The rule binds only the group
      *> that carries the VALUE: G4, with no group VALUE, holds COMP,
      *> SYNCHRONIZED and JUSTIFIED items whose own entries have VALUE.
      *> §1985:VI.5.15.6 GR3 gives the content: "the group area is
      *> initialized without consideration for the individual
      *> elementary or group items contained within this group."
      *> Each leg fails if the translator refuses the explicit DISPLAY
      *> usage under a group VALUE, or if the group literal is not laid
      *> over the subordinate positions left to right.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F1101.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1 VALUE "ABC123".
           05  G1-A  PIC X(3) USAGE IS DISPLAY.
           05  G1-B  PIC 9(3) USAGE DISPLAY.
       01  G2 VALUE ALL "7".
           05  G2-S  USAGE IS DISPLAY.
               10  G2-N  PIC 99.
           05  G2-X  PIC X.
       01  G3 VALUE SPACES.
           05  G3-S  USAGE IS DISPLAY.
               10  G3-T  PIC XX.
       01  G4.
           05  G4-C  PIC 9(4) USAGE IS COMPUTATIONAL SYNCHRONIZED
                     VALUE 12.
           05  G4-J  PIC X(4) JUSTIFIED RIGHT.
       01  W-N       PIC 9(4).
       01  G1-B-E PIC ZZ9.
       01  G2-N-E PIC Z9.
       01  W-N-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "G1-A " G1-A.
           MOVE G1-B TO G1-B-E
           DISPLAY "G1-B " G1-B-E.
           ADD 1 TO G1-B.
           MOVE G1-B TO G1-B-E
           DISPLAY "G1-B+1 " G1-B-E.
           ADD 1 TO G2-N.
           MOVE G2-N TO G2-N-E
           DISPLAY "G2-N+1 " G2-N-E.
           DISPLAY "G2-X " G2-X.
           DISPLAY "G3 [" G3-T "]".
           MOVE G4-C TO W-N.
           MOVE W-N TO W-N-E
           DISPLAY "G4-C " W-N-E.
           MOVE "AB" TO G4-J.
           DISPLAY "G4-J [" G4-J "]".
           EXIT PROGRAM.
       END PROGRAM G85F1101.
      *>--- test
      *> id: 1985-GR-VI_5_15_6-5
      *> rules: [1985-GR-VI.5.15.6-5]
      *> accept: [85]
      *>---
      *> §1985:VI.5.15.6 GR5 (THE VALUE CLAUSE). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALODO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77  N PIC 9 VALUE 1.
       01  G VALUE "ABCDE".
           05  E PIC X OCCURS 1 TO 5 TIMES DEPENDING ON N.
       PROCEDURE DIVISION.
       P1.
           DISPLAY G.
           MOVE 5 TO N.
           DISPLAY G.
           EXIT PROGRAM.
       END PROGRAM VALODO.
      *>--- test
      *> id: 1985-SR-VI_5_15_3-2
      *> rules: [1985-SR-VI.5.15.3-2]
      *> portable: unverified
      *>---
      *> §1985:VI.5.15.3 SR2 (THE VALUE CLAUSE). A refusal: the rule
      *> forbids line 6 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL1625 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALSGN.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-NUM PIC 9(3) VALUE -5.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY WS-NUM.
           STOP RUN.
      *>--- test
      *> id: 1985-SR-VI_5_15_3-3
      *> rules: [1985-SR-VI.5.15.3-3]
      *> portable: unverified
      *>---
      *> §1985:VI.5.15.3 SR3 (THE VALUE CLAUSE). A refusal: the rule
      *> forbids line 7 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL1570 there; a compiler that accepts it fails.
      *> Placed from written and run by the witness-drafting pass (a
      *> rule the audit never drafted) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VAL85SR3.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-FIT              PIC ZZ9  VALUE " 12".
       01  WS-EDIT             PIC ZZ9  VALUE "1234".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "[" WS-FIT "]".
           DISPLAY "[" WS-EDIT "]".
           STOP RUN.
      *>--- test
      *> id: pb5190-condition-name-value-oversize-1985
      *> rules: [1985-SR-VI.5.15.3-3, SR-13.18.63.3-4]
      *> portable: unverified
      *>---
      *> kb/Work PB5190 - §1985:VI.5.15.3 SR3 (cite.py --check OK): "Nonnumeric
      *> literals in a VALUE clause of an item must not exceed the size
      *> indicated by the PICTURE clause." A condition-name's PICTURE is its
      *> conditional variable's (§1985:VI.5.15.5 GR1), here X, one position,
      *> and the literal "cd" has two: refused at COBOL-85 (COBOL1740), the
      *> numeric sentence of the same rule having refused 88 VALUE 123 under
      *> PIC 99 already. From 2002 the size sentence names "an elementary
      *> item" and "an explicit PICTURE clause" (§2002:13.16.61.2 SR4), so
      *> the same program is a legal, permanently false condition there
      *> (pb598_condition_name_value_size, accepted from 2002).
      *> Fails if: the program compiles at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5190OVR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  XV PIC X VALUE "c".
           88  XC VALUE "cd".
       PROCEDURE DIVISION.
       P1.
           SET XC TO TRUE.
           IF XC DISPLAY "XC TRUE" ELSE DISPLAY "XC FALSE".
           STOP RUN.
      *>--- test
      *> id: pb5190_condition_name_value_fits
      *> rules: [1985-SR-VI.5.15.3-3, SR-13.18.63.3-4]
      *> accept: [85]
      *>---
      *> kb/Work PB5190 - the legal side of §1985:VI.5.15.3 SR3 (cite.py --check
      *> OK): "Nonnumeric literals in a VALUE clause of an item must not exceed
      *> the size indicated by the PICTURE clause." A condition-name takes its
      *> conditional variable's PICTURE (§1985:VI.5.15.5 GR1: "The
      *> characteristics of a condition-name are implicitly those of its
      *> conditional variable."), here X(3). A literal of exactly 3 characters
      *> and one of 2 (aligned as for an alphanumeric item, left with space
      *> fill, §1985:VI.5.15.4 GR1b) both fit.
      *> DERIVATION: SET XC TO TRUE stores "ABC" in XV, so XC is true and XD
      *> ("AB " after the space fill) is false; SET XD TO TRUE stores "AB " and
      *> reverses both. The oversize literal is refused at 85, see
      *> pb5190-condition-name-value-oversize-1985.
      *> Fails if: either condition-name is refused, or SET stores other than
      *> the literal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5190FIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  XV PIC X(3) VALUE SPACES.
           88  XC VALUE "ABC".
           88  XD VALUE "AB".
       PROCEDURE DIVISION.
       P1.
           SET XC TO TRUE.
           IF XC DISPLAY "XC TRUE [" XV "]" ELSE DISPLAY "XC FALSE".
           IF XD DISPLAY "XD TRUE" ELSE DISPLAY "XD FALSE".
           SET XD TO TRUE.
           IF XC DISPLAY "XC TRUE" ELSE DISPLAY "XC FALSE".
           IF XD DISPLAY "XD TRUE [" XV "]" ELSE DISPLAY "XD FALSE".
           EXIT PROGRAM.
       END PROGRAM PB5190FIT.
