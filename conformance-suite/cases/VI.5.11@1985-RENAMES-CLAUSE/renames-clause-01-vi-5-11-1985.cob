      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g85_bf11_05
      *> rules: [1985-GR-VI.5.11.4-2]
      *> accept: [85]
      *>---
      *> §1985:VI.5.11.4 GR2 - "When data-name-3 is not specified, all of
      *> the data attributes of data-name-2 become the data attributes for
      *> data-name-1." Each 66 entry below renames ONE item, so it must
      *> behave as that item when it is a receiving operand:
      *>   RN renames N, PIC 9(3)V9: MOVE 7.25 TO RN aligns on the
      *>      decimal point and truncates to 007.2 (VI.6.19.4 GR4b); the
      *>      V occupies no position, so the 4 characters of N, shown
      *>      through the alphanumeric view NX (DISPLAY's conversion of
      *>      a numeric item is the implementor's, VI.6.10.4 GR1), are
      *>      "0072"; an alphanumeric RN would give "7.25".
      *>   RJ renames J, PIC X(4) JUSTIFIED RIGHT: MOVE "AB" TO RJ puts
      *>      [  AB] (VI.5.6.4 GR1); without JUSTIFIED it would be [AB  ].
      *>   RE renames E, PIC ZZ9: MOVE 5 TO RE edits to [  5].
      *>   RG renames G, a group of 3 characters: MOVE "PQRST" TO RG is
      *>      an alphanumeric move truncated to [PQR] (G1 "P", G2 "QR").
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. G85BF1105.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01  REC.
000600     05  N     PIC 9(3)V9.
000700     05  J     PIC X(4) JUSTIFIED RIGHT.
000800     05  E     PIC ZZ9.
000900     05  G.
001000         10  G1    PIC X.
001100         10  G2    PIC XX.
001200 66  RN RENAMES N.
001300 66  RJ RENAMES J.
001400 66  RE RENAMES E.
001500 66  RG RENAMES G.
001600 01  RX REDEFINES REC.
001700     05  NX    PIC X(4).
001800     05  FILLER PIC X(10).
001900 PROCEDURE DIVISION.
002000 MAIN-PARA.
002100     MOVE 7.25 TO RN.
002200     MOVE "AB" TO RJ.
002300     MOVE 5 TO RE.
002400     MOVE "PQRST" TO RG.
002500     DISPLAY "N=" NX.
002600     DISPLAY "J=[" J "]".
002700     DISPLAY "E=[" E "]".
002800     DISPLAY "G1=" G1 " G2=" G2.
002900     EXIT PROGRAM.
       END PROGRAM G85BF1105.
      *>--- test
      *> id: 1985-SR-VI_5_11_3-3
      *> rules: [1985-SR-VI.5.11.3-3]
      *> portable: unverified
      *>---
      *> §1985:VI.5.11.3 SR3 (THE RENAMES CLAUSE). A refusal: the rule
      *> forbids line 9 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL2740 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RENTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
           05  A PIC X(2) VALUE "AB".
           05  B PIC X(2) OCCURS 2 TIMES.
           05  C PIC X(2) VALUE "CD".
       66  R RENAMES B.
       PROCEDURE DIVISION.
       P1.
           DISPLAY R.
           STOP RUN.
      *>--- test
      *> id: 1985-SR-VI_5_11_3-4
      *> rules: [1985-SR-VI.5.11.3-4]
      *> portable: unverified
      *>---
      *> §1985:VI.5.11.3 SR4 (THE RENAMES CLAUSE). A refusal: the rule
      *> "A 66 level entry cannot rename another 66 level entry" forbids
      *> line 20 of the file below (R2 renames the level 66 entry R1),
      *> and WiseOwl refuses it at 85 with COBOL2740 there; a compiler
      *> that accepts it fails (kb/Work PB5772).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RENSR4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC1.
           05  A PIC X(2) VALUE "AB".
           05  B PIC X(2) VALUE "CD".
       66  R1 RENAMES A THRU B.
       66  R2 RENAMES R1.
       PROCEDURE DIVISION.
       P1.
           DISPLAY R2.
           STOP RUN.
      *>--- test
      *> id: pb5870_renames_same_word_two_items_85
      *> rules: [1985-SR-VI.5.11.3-4]
      *> accept: [85]
      *>---
      *> kb/Work PB5870, item 2. §1985:VI.5.11.3 SR4: data-name-2 and
      *> data-name-3 "cannot be the same data-name". The determination
      *> D-85-RENAMES-SAME-NAME (docs/conformance/3/): the same
      *> data-name is the same item, not the same word, as GnuCOBOL
      *> compares the two resolved items, so A OF G1 THRU A OF G2 names
      *> two items and compiles. §1985:VI.5.11.4 GR1: R-QQ "includes all
      *> elementary items starting with data-name-2" and concluding with
      *> data-name-3: A of G1 (AB), B (CD) and A of G2 (EF), so the
      *> line is QQ=ABCDEF. A compiler that compared the words
      *> would refuse the entry and print nothing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5870REN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W.
           05  G1.
               10  A PIC X(2) VALUE "AB".
               10  B PIC X(2) VALUE "CD".
           05  G2.
               10  A PIC X(2) VALUE "EF".
               10  C PIC X(2) VALUE "GH".
       66  R-QQ RENAMES A OF G1 THRU A OF G2.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "QQ=" R-QQ.
           EXIT PROGRAM.
       END PROGRAM PB5870REN.
      *>--- test
      *> id: 1985-SR-VI_5_11_3-5
      *> rules: [1985-SR-VI.5.11.3-5]
      *> accept: [85]
      *>---
      *> §1985:VI.5.11.3 SR5 (THE RENAMES CLAUSE). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RENQ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC-1.
           05  FLD-A PIC X(2) VALUE "AA".
           05  FLD-B PIC X(2) VALUE "BB".
       01  REC-2.
           05  FLD-A PIC X(2) VALUE "CC".
           05  FLD-B PIC X(2) VALUE "DD".
           05  FLD-C PIC X(2) VALUE "EE".
       66  REN-X RENAMES FLD-A OF REC-2 THRU FLD-B OF REC-2.
       PROCEDURE DIVISION.
       P1.
           DISPLAY REN-X.
           EXIT PROGRAM.
       END PROGRAM RENQ.
      *>--- test
      *> id: g85_bf10_05
      *> rules: [1985-SR-VI.5.11.3-5]
      *> accept: [85]
      *>---
      *> §1985:VI.5.11.3 SR5 - "Data-name-2 and data-name-3 may be qualified."
      *> FA and FB each occur twice in REC (under S1 and under S2), so every
      *> RENAMES operand below must be qualified to be unique.
      *>   RN1=CDEF     : FB OF S1 THRU FA OF S2.
      *>   RN2=EF       : FA OF S2 alone.
      *>   RN3=ABCD     : FA IN S1 IN REC THRU FB IN S1 (two-level qualifiers).
      *>   REC=ABWXYZGH : a MOVE to RN1 lands on FB OF S1 and FA OF S2 only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF1005.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
           05  S1.
               10  FA              PIC X(2) VALUE "AB".
               10  FB              PIC X(2) VALUE "CD".
           05  S2.
               10  FA              PIC X(2) VALUE "EF".
               10  FB              PIC X(2) VALUE "GH".
       66  RN1 RENAMES FB OF S1 THRU FA OF S2.
       66  RN2 RENAMES FA OF S2.
       66  RN3 RENAMES FA IN S1 IN REC THROUGH FB IN S1.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "RN1=" RN1.
           DISPLAY "RN2=" RN2.
           DISPLAY "RN3=" RN3.
           MOVE "WXYZ" TO RN1.
           DISPLAY "REC=" REC.
           EXIT PROGRAM.
       END PROGRAM G85BF1005.
