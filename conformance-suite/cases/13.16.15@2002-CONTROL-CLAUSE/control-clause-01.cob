      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2-control-forms-cd
      *> rules: [2002-FMT-13.16.15.1, 2002-SR-13.16.15.2-3, 2002-SR-13.16.15.2-4, 2002-GR-13.16.15.3-4]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:13.16.15.1 - the CONTROL clause format (IS and ARE
      *>   are optional words, the 2002 page 277 diagram): R-A writes
      *>   CONTROL {data-name-1}... (IS omitted), R-B CONTROLS ARE
      *>   FINAL [data-name-1]..., R-C CONTROLS data-name-1 (ARE
      *>   omitted). CONTROL IS FINAL alone is g2sum01 (13.16.52).
      *>   cite.py: OK §2002:13.16.15.2 SR1 "CONTROL and CONTROLS are
      *>   synonyms."
      *> §2002:13.16.15.2 SR3 - "Data-name-1 may be qualified." (cite.py
      *>   OK): R-A names K OF REC-A and K OF REC-B, two items both
      *>   called K; R-B names CD-K OF CDIN-REC, an item of a record
      *>   under a CD (only the report section is excluded, SR2).
      *> §2002:13.16.15.2 SR4 - "Data-name-1 may be reference modified.
      *>   If it is, leftmost-position and length shall be integer
      *>   literals." (cite.py OK): K OF REC-B (1:2), CD-K OF
      *>   CDIN-REC (1:2). The control data item is the two leftmost
      *>   characters only.
      *> §2002:13.16.15.3 GR4a - "the corresponding prior controls are
      *>   stored in the control data items before any control footing
      *>   is printed" and then "the control data items are restored
      *>   from the prior controls to their new current values"
      *>   (cite.py OK); GR4b - "If no control footing is defined for
      *>   the report, the new current values of the control data
      *>   items are stored in the corresponding prior controls"
      *>   (cite.py OK). GR3 saves the priors at the first GENERATE
      *>   and compares major to minor; GR5 stores the priors before
      *>   each footing at TERMINATE (cite.py OK). Footings print
      *>   lowest level up (§2002:13.16.55.3 GR6e, cite.py OK);
      *>   control headings print at the first GENERATE and before
      *>   the detail of a break (§2002:13.16.55.3 GR6c, cite.py OK).
      *> The communication facility is obsolete at 2002 (COBOL0903
      *> warning), which does not fail the case.
      *>
      *> DERIVATION (lines A:, B:, C: are the non-blank report lines).
      *> R-A: major K OF REC-A, minor K OF REC-B (1:2).
      *>  G1 AAAA XX11  priors AAAA, XX             -> AAAA XX11
      *>  G2 AAAA XX22  XX = XX: no break (SR4: only 1:2 is a control)
      *>                                            -> AAAA XX22
      *>  G3 AAAA YY33  minor break: K OF REC-B(1:2) holds prior XX
      *>                while CF-B prints           -> CF-B XX33
      *>                restored, then detail       -> AAAA YY33
      *>  G4 BBBB YY33  major break: CF-B then CF-A with priors
      *>                                            -> CF-B YY33
      *>                                            -> CF-A AAAA
      *>                                            -> BBBB YY33
      *>  TERMINATE     GR5                         -> CF-B YY33
      *>                                            -> CF-A BBBB
      *> R-B: FINAL, then CD-K OF CDIN-REC (1:2) in the CD record.
      *>  G1 AA11 -> AA11; G2 AA22 (no break) -> AA22
      *>  G3 BB33 break: prior AA in (1:2) -> CF AA33, restored
      *>          -> BB33
      *>  G4 BB44 no break -> BB44
      *>  CC55 moved, TERMINATE: prior BB in (1:2) before each footing
      *>          -> CF BB55, then FIN BB55
      *> R-C: CD-J, no control footing (GR4b), a control heading.
      *>  G1 P  first GENERATE: CH P, D P
      *>  G2 Q  break, no footing: prior becomes Q -> CH Q, D Q
      *>  G3 Q  prior is Q: no break                -> D Q
      *>  G4 R  break                               -> CH R, D R
      *> Each leg can fail: a compiler that compared all of K OF REC-B
      *> breaks at G2; one that skipped GR4a prints CF-B YY33 / CF BB33
      *> at G3; one that skipped GR5 prints CF CC55; one that kept the
      *> old prior under GR4b prints a second CH Q at G3; one that
      *> resolved K without its qualifier refuses or reads REC-A's K.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CTL03.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPA ASSIGN TO "g2ctl01a.rpt".
           SELECT RPB ASSIGN TO "g2ctl01b.rpt".
           SELECT RPC ASSIGN TO "g2ctl01c.rpt".
           SELECT BKA ASSIGN TO "g2ctl01a.rpt".
           SELECT BKB ASSIGN TO "g2ctl01b.rpt".
           SELECT BKC ASSIGN TO "g2ctl01c.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPA REPORT IS R-A.
       FD  RPB REPORT IS R-B.
       FD  RPC REPORT IS R-C.
       FD  BKA.
       01  BKA-REC PIC X.
       FD  BKB.
       01  BKB-REC PIC X.
       FD  BKC.
       01  BKC-REC PIC X.
       WORKING-STORAGE SECTION.
       01  REC-A.
           02  K       PIC X(4).
       01  REC-B.
           02  K       PIC X(4).
       01  WS-EOF      PIC 9 VALUE 0.
       01  WS-N        PIC 99 VALUE 0.
       01  WS-TAG      PIC XX VALUE SPACES.
       01  WS-BYTE     PIC X.
       01  WS-LINE     PIC X(20) VALUE SPACES.
       COMMUNICATION SECTION.
       CD  CDIN FOR INPUT.
       01  CDIN-REC.
           02  CD-Q    PIC X(12).
           02  CD-K    PIC X(4).
           02  CD-J    PIC X.
           02  FILLER  PIC X(70).
       REPORT SECTION.
       RD  R-A CONTROL K OF REC-A K OF REC-B (1:2).
       01  DT-A TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(4) SOURCE K OF REC-A.
           05  COLUMN 6 PIC X(4) SOURCE K OF REC-B.
       01  TYPE CONTROL FOOTING K OF REC-A LINE PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "CF-A ".
           05  COLUMN 6 PIC X(4) SOURCE K OF REC-A.
       01  TYPE CONTROL FOOTING K OF REC-B (1:2) LINE PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "CF-B ".
           05  COLUMN 6 PIC X(4) SOURCE K OF REC-B.
       RD  R-B CONTROLS ARE FINAL CD-K OF CDIN-REC (1:2).
       01  DT-B TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(4) SOURCE CD-K.
       01  TYPE CONTROL FOOTING CD-K OF CDIN-REC (1:2) LINE PLUS 1.
           05  COLUMN 1 PIC X(3) VALUE "CF ".
           05  COLUMN 4 PIC X(4) SOURCE CD-K.
       01  TYPE CONTROL FOOTING FINAL LINE PLUS 1.
           05  COLUMN 1 PIC X(4) VALUE "FIN ".
           05  COLUMN 5 PIC X(4) SOURCE CD-K.
       RD  R-C CONTROLS CD-J.
       01  TYPE CONTROL HEADING CD-J LINE PLUS 1.
           05  COLUMN 1 PIC X(3) VALUE "CH ".
           05  COLUMN 4 PIC X SOURCE CD-J.
       01  DT-C TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(2) VALUE "D ".
           05  COLUMN 3 PIC X SOURCE CD-J.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPA
           INITIATE R-A
           MOVE "AAAA" TO K OF REC-A
           MOVE "XX11" TO K OF REC-B
           GENERATE DT-A
           MOVE "XX22" TO K OF REC-B
           GENERATE DT-A
           MOVE "YY33" TO K OF REC-B
           GENERATE DT-A
           MOVE "BBBB" TO K OF REC-A
           GENERATE DT-A
           TERMINATE R-A
           CLOSE RPA
           OPEN OUTPUT RPB
           INITIATE R-B
           MOVE "AA11" TO CD-K
           GENERATE DT-B
           MOVE "AA22" TO CD-K
           GENERATE DT-B
           MOVE "BB33" TO CD-K
           GENERATE DT-B
           MOVE "BB44" TO CD-K
           GENERATE DT-B
           MOVE "CC55" TO CD-K
           TERMINATE R-B
           CLOSE RPB
           OPEN OUTPUT RPC
           INITIATE R-C
           MOVE "P" TO CD-J
           GENERATE DT-C
           MOVE "Q" TO CD-J
           GENERATE DT-C
           GENERATE DT-C
           MOVE "R" TO CD-J
           GENERATE DT-C
           TERMINATE R-C
           CLOSE RPC
           MOVE "A:" TO WS-TAG
           MOVE 0 TO WS-EOF
           OPEN INPUT BKA
           PERFORM UNTIL WS-EOF = 1
               READ BKA
                   AT END MOVE 1 TO WS-EOF
                   NOT AT END MOVE BKA-REC TO WS-BYTE
                              PERFORM TAKE-BYTE
               END-READ
           END-PERFORM
           CLOSE BKA
           IF WS-N > 0 PERFORM SHOW-LINE END-IF
           MOVE "B:" TO WS-TAG
           MOVE 0 TO WS-EOF
           OPEN INPUT BKB
           PERFORM UNTIL WS-EOF = 1
               READ BKB
                   AT END MOVE 1 TO WS-EOF
                   NOT AT END MOVE BKB-REC TO WS-BYTE
                              PERFORM TAKE-BYTE
               END-READ
           END-PERFORM
           CLOSE BKB
           IF WS-N > 0 PERFORM SHOW-LINE END-IF
           MOVE "C:" TO WS-TAG
           MOVE 0 TO WS-EOF
           OPEN INPUT BKC
           PERFORM UNTIL WS-EOF = 1
               READ BKC
                   AT END MOVE 1 TO WS-EOF
                   NOT AT END MOVE BKC-REC TO WS-BYTE
                              PERFORM TAKE-BYTE
               END-READ
           END-PERFORM
           CLOSE BKC
           IF WS-N > 0 PERFORM SHOW-LINE END-IF
           GOBACK.
       TAKE-BYTE.
           EVALUATE WS-BYTE
               WHEN X"0A" PERFORM SHOW-LINE
               WHEN X"0D" CONTINUE
               WHEN X"0C" CONTINUE
               WHEN OTHER
                   ADD 1 TO WS-N
                   MOVE WS-BYTE TO WS-LINE(WS-N:1)
           END-EVALUATE.
       SHOW-LINE.
           IF WS-LINE NOT = SPACES DISPLAY WS-TAG WS-LINE END-IF
           MOVE SPACES TO WS-LINE
           MOVE 0 TO WS-N.
       END PROGRAM G2CTL03.
      *>--- test
      *> id: g2ctl01_hierarchy_order_cd_control
      *> rules: [2002-GR-13.16.15.3-1, 2002-GR-13.16.15.3-3]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:13.16.15.3 GR1 - the order of the CONTROL operands sets
      *> the hierarchy: "The order of appearance of the operands of the
      *> CONTROL clause establishes the levels of the control hierarchy"
      *>   cite.py: OK  §2002:13.16.15.3 GR1
      *> §2002:13.16.15.3 GR3 - the first GENERATE saves the priors;
      *> later ones test "in order major to minor, for equality with the
      *> corresponding prior control", and a change breaks that level and
      *> every lower one.
      *>   cite.py: OK  §2002:13.16.15.3 GR3
      *> The minor/major control CD-B is a CD record item: the 2002 rule
      *> reaches control data items in the communication section too (the
      *> facility is obsolete at 2002 and draws COBOL0903, a warning).
      *> Printing order (§2002:13.16.55.3):
      *>   GR6c "in order of control levels from highest to lowest" (first
      *>   GENERATE) and "in order of control levels from the level of the
      *>   control break down to the lowest" (after a break);
      *>   GR6e "in order of controls from the lowest up to the level of
      *>   the control break" (GENERATE) and "in order of controls from
      *>   lowest to highest" (TERMINATE).
      *>   cite.py: OK for each quotation  §2002:13.16.55.3 GR6c / GR6e
      *> R-1 is CONTROLS ARE WS-A CD-B (WS-A major); R-2 is CONTROLS ARE
      *> CD-B WS-A (CD-B major). Same data, both reports:
      *>   G1 A=1 B=X  first GENERATE  R-1: HA HB D1X     R-2: HB HA D1X
      *>   G2 A=1 B=Y  B changed       R-1: minor break -> FB HB D1Y
      *>                               R-2: major break -> FA FB HB HA D1Y
      *>   G3 A=2 B=Y  A changed       R-1: major break -> FB FA HA HB D2Y
      *>                               R-2: minor break -> FA HA D2Y
      *>   G4 unchanged                both: no break   -> D2Y
      *>   TERMINATE                   R-1: FB FA       R-2: FA FB
      *> Fails if the hierarchy ignored operand order (R-1 and R-2 would
      *> print alike), if a change at the minor level broke the major one
      *> (R-1 G2 or R-2 G3 would print FA), if a major change did not break
      *> the lower level (R-2 G2 or R-1 G3 would lack FB/FA), or if the CD
      *> item were not saved and compared (no break at R-1 G2 / R-2 G2).
      *> R-1 declares its CH and CF groups against the operand order
      *> (CH CD-B before CH WS-A, CF WS-A before CF CD-B) and R-2 in
      *> it, so a hierarchy taken from the order of the group entries
      *> rather than from the operands (GR1) also fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CTL01.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0C SYM-X0D
               ARE 11 13 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT1 ASSIGN TO "G2CTL01A.TXT".
           SELECT PRT2 ASSIGN TO "G2CTL01B.TXT".
           SELECT CHK1 ASSIGN TO "G2CTL01A.TXT".
           SELECT CHK2 ASSIGN TO "G2CTL01B.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT1 REPORT IS R-1.
       FD  PRT2 REPORT IS R-2.
       FD  CHK1.
       01  CHK1-REC PIC X.
       FD  CHK2.
       01  CHK2-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-A    PIC X     VALUE SPACE.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-BYTE PIC X.
       01  WS-TAG  PIC X(2).
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LN   PIC 99    VALUE 0.
       01  WS-LINE PIC X(20) VALUE SPACES.
       COMMUNICATION SECTION.
       CD  CDIN FOR INPUT.
       01  CDIN-REC.
           02  CD-Q    PIC X(12).
           02  CD-B    PIC X.
           02  FILLER  PIC X(74).
       REPORT SECTION.
       RD  R-1 CONTROLS ARE WS-A CD-B
           PAGE LIMIT IS 60 LINES.
       01  TYPE CH CD-B LINE PLUS 1.
           02  COLUMN 1 PIC X(2) VALUE "HB".
       01  TYPE CH WS-A LINE PLUS 1.
           02  COLUMN 1 PIC X(2) VALUE "HA".
       01  D1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X    VALUE "D".
           02  COLUMN 2 PIC X    SOURCE WS-A.
           02  COLUMN 3 PIC X    SOURCE CD-B.
       01  TYPE CF WS-A LINE PLUS 1.
           02  COLUMN 1 PIC X(2) VALUE "FA".
       01  TYPE CF CD-B LINE PLUS 1.
           02  COLUMN 1 PIC X(2) VALUE "FB".
       RD  R-2 CONTROLS ARE CD-B WS-A
           PAGE LIMIT IS 60 LINES.
       01  TYPE CH CD-B LINE PLUS 1.
           02  COLUMN 1 PIC X(2) VALUE "HB".
       01  TYPE CH WS-A LINE PLUS 1.
           02  COLUMN 1 PIC X(2) VALUE "HA".
       01  D2 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X    VALUE "D".
           02  COLUMN 2 PIC X    SOURCE WS-A.
           02  COLUMN 3 PIC X    SOURCE CD-B.
       01  TYPE CF WS-A LINE PLUS 1.
           02  COLUMN 1 PIC X(2) VALUE "FA".
       01  TYPE CF CD-B LINE PLUS 1.
           02  COLUMN 1 PIC X(2) VALUE "FB".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT1 PRT2.
           INITIATE R-1 R-2.
           MOVE SPACES TO CDIN-REC.
           MOVE "1" TO WS-A.
           MOVE "X" TO CD-B.
           GENERATE D1.
           GENERATE D2.
           MOVE "Y" TO CD-B.
           GENERATE D1.
           GENERATE D2.
           MOVE "2" TO WS-A.
           GENERATE D1.
           GENERATE D2.
           GENERATE D1.
           GENERATE D2.
           TERMINATE R-1 R-2.
           CLOSE PRT1 PRT2.
           MOVE "R1" TO WS-TAG.
           MOVE "N" TO WS-EOF.
           OPEN INPUT CHK1.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK1
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END
                       MOVE CHK1-REC TO WS-BYTE
                       PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK1.
           IF WS-I > 0
               PERFORM SHOW-LINE
           END-IF.
           MOVE "R2" TO WS-TAG.
           MOVE "N" TO WS-EOF.
           MOVE 0 TO WS-LN.
           OPEN INPUT CHK2.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK2
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END
                       MOVE CHK2-REC TO WS-BYTE
                       PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK2.
           IF WS-I > 0
               PERFORM SHOW-LINE
           END-IF.
           GOBACK.
       TAKE-BYTE.
           EVALUATE TRUE
               WHEN WS-BYTE = SYM-X0A
                   PERFORM SHOW-LINE
               WHEN WS-BYTE = SYM-X0C
                   IF WS-I > 0
                       PERFORM SHOW-LINE
                   END-IF
               WHEN WS-BYTE = SYM-X0D
                   CONTINUE
               WHEN OTHER
                   ADD 1 TO WS-I
                   MOVE WS-BYTE TO WS-LINE(WS-I:1)
           END-EVALUATE.
       SHOW-LINE.
           ADD 1 TO WS-LN.
           DISPLAY WS-TAG " " WS-LN " [" WS-LINE(1:4) "]".
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
       END PROGRAM G2CTL01.
      *>--- test
      *> id: g2-control-cd-record-odo
      *> rules: [2002-SR-13.16.15.2-5]
      *> portable: unverified
      *>---
      *> §2002:13.16.15.2 SR5 - "The entry specified by data-name-1
      *> shall not have a variable-occurrence entry subordinate to it."
      *> The operand CD-G is a group of the record description entry
      *> that follows a CD (§2002:A.1.1: "The communication description
      *> entry is followed by none, one, or more record description
      *> entries"), and the OCCURS DEPENDING table CD-T is subordinate
      *> to it. The CD is an output CD, whose records have no size
      *> requirement (§2002:A.1.2.2 SR9), unlike an input CD's records,
      *> which shall be exactly 87 positions (SR5). The program is
      *> otherwise legal (CD-G is not in the
      *> report section, §2002:13.16.15.2 SR2), so the only refusal is
      *> SR5, reported at the RD that names CD-G. The communication
      *> facility draws the obsolete warning COBOL0903, which is not a
      *> refusal. Why it can fail: the SR5 screen walks only the
      *> working-storage, file and linkage sections and misses an
      *> operand defined in the communication section.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CTL02.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "g2ctl01.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01  WN PIC 9 VALUE 2.
       COMMUNICATION SECTION.
       CD  CDIN FOR OUTPUT.
       01  CDIN-REC.
           02  CD-Q    PIC X(12).
           02  CD-G.
               03  CD-T PIC X(15) OCCURS 1 TO 5 DEPENDING ON WN.
       REPORT SECTION.
       RD  R-1 CONTROLS ARE CD-G.
       01  DT-1 TYPE DE LINE PLUS 1.
           05  COLUMN 1 PIC X(2) VALUE "DT".
       PROCEDURE DIVISION.
       P1.
           STOP RUN.
