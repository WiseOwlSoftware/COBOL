      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-VI_6_25_4-4
      *> rules: [1985-GR-VI.6.25.4-4]
      *> accept: [85]
      *>---
      *> §1985:VI.6.25.4 GR4 (THE STRING STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R PIC X(10) VALUE "XXXXXXXXXX".
       01  S PIC X(5) VALUE "AB*CD".
       PROCEDURE DIVISION.
       P1.
           STRING S DELIMITED BY "*"
                  "EFG" DELIMITED BY SIZE
               INTO R.
           DISPLAY R.
           EXIT PROGRAM.
       END PROGRAM STRTST.
      *>--- test
      *> id: g85_f14_01
      *> rules: [1985-GR-VI.6.25.4-5]
      *> accept: [85]
      *>---
      *> §1985:VI.6.25.4 GR5 - the POINTER item 'must be set to an
      *> initial value greater than zero prior to the execution of the
      *> STRING statement'; set so, it names the first receiving
      *> position (§1985:VI.6.25.4 GR7: each character goes to the
      *> position the pointer designates, then the pointer is increased
      *> by one). L1: P = 3 puts AB at positions 3-4 of *****, P ends 5;
      *> it fails if the pointer is ignored (AB***) or reset. L2: P = 1
      *> fills all five, P ends 6, no overflow (§1985:VI.6.25.4 GR9 is
      *> tested only before each move). L3: P = 5 moves X to position 5,
      *> then P = 6 exceeds the size before Y: overflow, ****X, P 6.
      *> L4 contrasts GR5 with the value it forbids: P = 0 is less
      *> than one before the first move, so §1985:VI.6.25.4 GR9 gives
      *> overflow with no transfer and P stays 0.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F1401.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X  PIC X(5).
       01  P  PIC 99.
       01  P-E PIC Z9.
       PROCEDURE DIVISION.
       P1.
           MOVE ALL "*" TO X.
           MOVE 3 TO P.
           STRING "AB" DELIMITED BY SIZE INTO X WITH POINTER P
               ON OVERFLOW DISPLAY "L1 OVERFLOW"
               NOT ON OVERFLOW DISPLAY "L1 NO OVERFLOW"
           END-STRING.
           MOVE P TO P-E
           DISPLAY "L1 [" X "] " P-E.
           MOVE ALL "*" TO X.
           MOVE 1 TO P.
           STRING "ABCDE" DELIMITED BY SIZE INTO X WITH POINTER P
               ON OVERFLOW DISPLAY "L2 OVERFLOW"
               NOT ON OVERFLOW DISPLAY "L2 NO OVERFLOW"
           END-STRING.
           MOVE P TO P-E
           DISPLAY "L2 [" X "] " P-E.
           MOVE ALL "*" TO X.
           MOVE 5 TO P.
           STRING "XY" DELIMITED BY SIZE INTO X WITH POINTER P
               ON OVERFLOW DISPLAY "L3 OVERFLOW"
               NOT ON OVERFLOW DISPLAY "L3 NO OVERFLOW"
           END-STRING.
           MOVE P TO P-E
           DISPLAY "L3 [" X "] " P-E.
           MOVE ALL "*" TO X.
           MOVE 0 TO P.
           STRING "AB" DELIMITED BY SIZE INTO X WITH POINTER P
               ON OVERFLOW DISPLAY "L4 OVERFLOW"
               NOT ON OVERFLOW DISPLAY "L4 NO OVERFLOW"
           END-STRING.
           MOVE P TO P-E
           DISPLAY "L4 [" X "] " P-E.
           EXIT PROGRAM.
       END PROGRAM G85F1401.
      *>--- test
      *> id: 1985-GR-VI_6_25_4-9
      *> rules: [1985-GR-VI.6.25.4-9]
      *> accept: [85]
      *>---
      *> §1985:VI.6.25.4 GR9 (THE STRING STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STROVF.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-OUT  PIC X(5)  VALUE "*****".
       01  WS-PTR  PIC 99    VALUE 1.
       01  WS-PTR-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STRING "ABCDEFG" DELIMITED BY SIZE
               INTO WS-OUT WITH POINTER WS-PTR
               ON OVERFLOW DISPLAY "OVERFLOW1"
               NOT ON OVERFLOW DISPLAY "NO OVERFLOW1"
           END-STRING.
           DISPLAY WS-OUT.
           MOVE WS-PTR TO WS-PTR-E
           DISPLAY WS-PTR-E.
           MOVE "*****" TO WS-OUT.
           MOVE 0 TO WS-PTR.
           STRING "XY" DELIMITED BY SIZE
               INTO WS-OUT WITH POINTER WS-PTR
               ON OVERFLOW DISPLAY "OVERFLOW2"
               NOT ON OVERFLOW DISPLAY "NO OVERFLOW2"
           END-STRING.
           DISPLAY WS-OUT.
           MOVE WS-PTR TO WS-PTR-E
           DISPLAY WS-PTR-E.
           EXIT PROGRAM.
       END PROGRAM STROVF.
      *>--- test
      *> id: 1985-SR-VI_6_25_3-2
      *> rules: [1985-SR-VI.6.25.3-2]
      *> portable: unverified
      *>---
      *> §1985:VI.6.25.3 SR2 (THE STRING STATEMENT). A refusal: the rule
      *> forbids line 8 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL1626 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  OUT-X PIC X(5) VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STRING 5 DELIMITED BY SIZE INTO OUT-X.
           DISPLAY OUT-X.
           STOP RUN.
