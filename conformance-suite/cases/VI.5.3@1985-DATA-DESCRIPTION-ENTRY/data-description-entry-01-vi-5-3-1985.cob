      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-VI_5_3_2
      *> rules: [1985-FMT-VI.5.3.2]
      *> accept: [85]
      *>---
      *> §1985:VI.5.3.2 (THE DATA DESCRIPTION ENTRY). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DDE1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A.
           05  FILLER PIC X(3) VALUE "ABC".
           05  B PIC 9(3) USAGE IS DISPLAY VALUE 123.
       01  C REDEFINES A PIC X(6).
       01  T.
           05  E PIC X OCCURS 3 TIMES.
       01  R.
           05  R1 PIC X(2) VALUE "PQ".
           05  R2 PIC 9 VALUE 5.
               88  R2-MID VALUES ARE 3 THRU 6 9.
           05  R3 PIC X(2) VALUE "RS".
           05  R4 PIC S9(3) SIGN IS LEADING SEPARATE CHARACTER.
           05  R5 PIC X(5) JUSTIFIED RIGHT.
           05  R6 PIC 9(3) BLANK WHEN ZERO.
       66  R23 RENAMES R2 THRU R3.
       01  R4-E PIC +999.
       01  R6-E PIC ZZ9 BLANK WHEN ZERO.
       PROCEDURE DIVISION.
       P1.
           MOVE "XYZ" TO T.
           DISPLAY C.
           DISPLAY E (2).
           DISPLAY R23.
           IF R2-MID
           DISPLAY "MID".
           MOVE -12 TO R4.
           MOVE R4 TO R4-E
           DISPLAY R4-E.
           MOVE "AB" TO R5.
           DISPLAY "[" R5 "]".
           MOVE ZERO TO R6.
           MOVE R6 TO R6-E
           DISPLAY "[" R6-E "]".
           EXIT PROGRAM.
       END PROGRAM DDE1.
      *>--- test
      *> id: 1985-GR-VI_5_3_4-1
      *> rules: [1985-GR-VI.5.3.4-1]
      *> portable: unverified
      *>---
      *> §1985:VI.5.3.4 GR1 (THE DATA DESCRIPTION ENTRY). A refusal: the
      *> rule forbids line 6 of the program below, and WiseOwl refuses
      *> it at 85 with COBOL2403 there; a compiler that accepts it
      *> fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. JUSTGRP.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G JUSTIFIED RIGHT.
           05  A PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       P1.
           DISPLAY A.
           STOP RUN.
      *>--- test
      *> id: pb5993-justified-on-group-cites-1985-85
      *> rules: [1985-GR-VI.5.3.4-1]
      *> portable: unverified
      *>---
      *> kb/Work PB5993. A refusal at 85. §1985:VI.5.3.4 GR1 (cite.py:
      *> OK): "The clauses SYNCHRONIZED, PICTURE, JUSTIFIED, and BLANK
      *> WHEN ZERO must not be specified except for an elementary data
      *> item." G is a group item, so its JUSTIFIED clause is refused
      *> (COBOL2403), and the refusal cites the clause of the edition
      *> the program is compiled at, never §2023:13.16.3 SR11. A
      *> compiler that accepts the clause on a group, or a refusal
      *> citing another edition's clause, fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5993J.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G JUSTIFIED RIGHT.
          05 A PIC X(3).
       PROCEDURE DIVISION.
       P-1.
           MOVE "AB" TO A
           STOP RUN.
      *>--- test
      *> id: 1985-GR-VI_5_3_4-2
      *> rules: [1985-GR-VI.5.3.4-2]
      *> accept: [85]
      *>---
      *> §1985:VI.5.3.4 GR2 (THE DATA DESCRIPTION ENTRY). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COND88.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  GRP.
           88  GRP-OK VALUE "AB12".
           05  G-A PIC XX VALUE "AB".
           05  G-B PIC 99 VALUE 12.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF GRP-OK
               DISPLAY "GROUP TRUE"
           ELSE
               DISPLAY "GROUP FALSE".
           MOVE "XY" TO G-A.
           IF GRP-OK
               DISPLAY "GROUP TRUE"
           ELSE
               DISPLAY "GROUP FALSE".
           EXIT PROGRAM.
       END PROGRAM COND88.
      *>--- test
      *> id: g85_bf10_01
      *> rules: [1985-GR-VI.5.3.4-3]
      *> accept: [85]
      *>---
      *> §1985:VI.5.3.4 GR3 - "Multiple level 01 entries subordinate to any
      *> given level indicator other than the level indicator RD ... represent
      *> implicit redefinitions of the same area." Two 01 records under one FD.
      *>   B2=DEF        : REC-A is moved, REC-B's second half is read back.
      *>   A=XYZDEF      : B1 of REC-B is moved, REC-A shows it.
      *>   B1=XYZ B2=DEF : after READ the one record area is seen through REC-B.
      *> Each leg fails if the two 01 entries get separate storage.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF1001.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "bf1001.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F1
           LABEL RECORDS ARE STANDARD.
       01  REC-A                   PIC X(6).
       01  REC-B.
           05  B1                  PIC X(3).
           05  B2                  PIC X(3).
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F1.
           MOVE "ABCDEF" TO REC-A.
           DISPLAY "B2=" B2.
           MOVE "XYZ" TO B1.
           DISPLAY "A=" REC-A.
           WRITE REC-A.
           CLOSE F1.
           OPEN INPUT F1.
           READ F1 AT END DISPLAY "NO RECORD".
           DISPLAY "B1=" B1 " B2=" B2.
           CLOSE F1.
           EXIT PROGRAM.
       END PROGRAM G85BF1001.
      *>--- test
      *> id: g85_bf08_02
      *> rules: [1985-SR-VI.5.3.3-1]
      *> accept: [85]
      *>---
      *> §1985:VI.5.3.3 SR1 - "Level-number in format 1 may be any number
      *> from 01 through 49 or 77." The program uses the bounds and
      *> interior values of that range: 01, 02, 05, 10, 49 and 77, so a
      *> compiler that refused any of them (49 is the upper bound) rejects
      *> legal source. The hierarchy those numbers build is then
      *> observed: R1=[ABCD] is the 01 group of its four one-character
      *> elementaries, H=[BC] the 10 group of its two 49 items, S=[77]
      *> the 77 item, T=[XY] the 01/02 record; after MOVE "YZ" TO WS-H
      *> the record reads R2=[AYZD] - a compiler that did not
      *> subordinate the 49 items to the 10 group would not change
      *> positions 2 and 3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF0802.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77  WS-77 PIC X(2) VALUE "77".
       01  WS-REC.
           05  WS-A PIC X VALUE "A".
           05  WS-G.
               10  WS-H.
                   49  WS-B PIC X VALUE "B".
                   49  WS-C PIC X VALUE "C".
           05  WS-D PIC X VALUE "D".
       01  WS-TWO.
           02  WS-T1 PIC X VALUE "X".
           02  WS-T2 PIC X VALUE "Y".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "R1=[" WS-REC "]".
           DISPLAY "H=[" WS-H "]".
           DISPLAY "S=[" WS-77 "]".
           DISPLAY "T=[" WS-TWO "]".
           MOVE "YZ" TO WS-H.
           DISPLAY "R2=[" WS-REC "]".
           EXIT PROGRAM.
       END PROGRAM G85BF0802.
      *>--- test
      *> id: g85_bf09_01
      *> rules: [1985-SR-VI.5.3.3-2]
      *> accept: [85]
      *>---
      *> §1985:VI.5.3.3 SR2 - the data-name-1 or FILLER clause first,
      *> the REDEFINES clause next (or right after the level-number when
      *> neither is written), and the remaining clauses in any order.
      *>   cite.py: OK  §1985:VI.5.3.3 SR2 "The remaining clauses may be
      *>     written in any order"
      *>   cite.py: OK  §1985:VI.5.10.3 SR8 "Multiple redefinitions of
      *>     the same character positions must all use the data-name of
      *>     the entry that originally defined the area"
      *> DERIVATION. B, the FILLER entry and the unnamed entry each
      *> redefine A (SR2's three placements of REDEFINES); B is PIC 9(4)
      *> over A's "1234", so DISPLAY B shows 1234, and ADD 1 TO B leaves
      *> A "1235". C writes VALUE before PICTURE: XY. D writes USAGE and
      *> VALUE before PICTURE: 12. E writes SIGN and VALUE before
      *> PICTURE; a leading separate sign is the character "-" before
      *> the digit (§1985:VI.5.12.4 GR6c): -5. F writes JUSTIFIED before
      *> PICTURE, and MOVE "Z" right-justifies it: [   Z]. A compiler
      *> that refuses any of the orders fails to translate; one that
      *> misplaces a REDEFINES storage shows other digits on lines 1 and
      *> 2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF0901.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
           05  A PIC X(4) VALUE "1234".
           05  B REDEFINES A PIC 9(4).
           05  FILLER REDEFINES A PIC X(2).
           05  REDEFINES A PIC X(1).
       01  C VALUE "XY" PIC X(2).
       01  D USAGE DISPLAY VALUE 12 PIC 99.
       01  E SIGN LEADING SEPARATE VALUE -5 PIC S9.
       01  F JUST RIGHT PIC X(4).
       01  B-E PIC ZZZ9.
       01  D-E PIC Z9.
       01  E-E PIC +9.
       PROCEDURE DIVISION.
       P1.
           MOVE B TO B-E
           DISPLAY B-E.
           ADD 1 TO B.
           DISPLAY A.
           DISPLAY C.
           MOVE D TO D-E
           DISPLAY D-E.
           MOVE E TO E-E
           DISPLAY E-E.
           MOVE "Z" TO F.
           DISPLAY "[" F "]".
           EXIT PROGRAM.
       END PROGRAM G85BF0901.
      *>--- test
      *> id: 1985-SR-VI_5_3_3-3
      *> rules: [1985-SR-VI.5.3.3-3]
      *> portable: unverified
      *>---
      *> §1985:VI.5.3.3 SR3 (THE DATA DESCRIPTION ENTRY). A refusal: the
      *> rule forbids line 7 of the program below, and WiseOwl refuses
      *> it at 85 with COBOL0881 there; a compiler that accepts it
      *> fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICREQ.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77  WS-A PIC X VALUE "A".
       77  WS-B USAGE DISPLAY.
       PROCEDURE DIVISION.
       P1.
           DISPLAY WS-A.
           STOP RUN.
