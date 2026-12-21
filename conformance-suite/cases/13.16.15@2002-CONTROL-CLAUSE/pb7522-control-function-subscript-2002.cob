      *>--- conformance-case
      *> id: pb7522-control-function-subscript-2002
      *> rules: [2002-SR-13.16.15.2-3, 2002-GR-13.16.15.3-3,
      *>    2002-GR-13.16.15.3-4, 2002-GR-14.8.42.3-3,
      *>    2002-SR-13.16.55.2-10]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7522 - the clause's subscript is written as a
      *> function-identifier, FUNCTION MOD (V, 10), where the source
      *> test writes V. A subscript is an arithmetic expression
      *> (§2002:8.4.1.2.1), and an arithmetic expression may be an
      *> identifier referencing a numeric data item (§2002:8.8.1 p1),
      *> which a numeric function-identifier is. The subscript is
      *> evaluated where the clause identifies its operand, each time,
      *> as the data-name V was: V holds one digit, so MOD (V, 10) is V
      *> and every line below is the source test's.
      *> cite.py: OK  §2002:8.4.1.2.1, §2002:8.8.1 p1
      *>
      *> kb/Work PB7522 - a COBOL-2002 CONTROL operand takes a subscript
      *> of any form ("Data-name-1 may be qualified", §2002:13.16.15.2
      *> SR3; §2002:5.1.3), and each GENERATE and TERMINATE identifies
      *> the control data item once, as its first act: the save, the
      *> test, the swap of GR4a and its restore address one item
      *> (§2002:13.16.15.3 GR3/GR4a; §2002:14.8.42.3 GR3a/GR3d). The
      *> footing's declarative changes the subscript I (USE BEFORE
      *> REPORTING bars altering only "the value of any control data
      *> item", §2002:14.8.45.2 SR11), which must not move the restore.
      *> The TYPE CF operand is written K (I): the same words as the
      *> CONTROL operand (§2002:13.16.55.2 SR10).
      *> Derived, K(1)="A", K(2)="Z", I=1:
      *>   GENERATE x2: priors saved, then no break.
      *>   MOVE "B" TO K(1); GENERATE: K(1) breaks. The prior "A" is
      *>   stored in K(1) before the footing (GR4a): "CF A Z 1"; the
      *>   declarative moves 2 to I; the restore puts "B" back in K(1),
      *>   the item identified, and K(2) is untouched: "GENERATE B Z 2".
      *>   TERMINATE identifies K(I) = K(2); GR3a stores the prior "B"
      *>   there: "CF B B 2"; the declarative moves 1 to I; GR3d restores
      *>   K(2) to "Z": "TERMINATE B Z 1".
      *> A compiler that read I at each act would restore into K(2)
      *> after the first footing ("GENERATE A B 2").
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7522C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb7522-control-held-2002.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01 WS-T.
          05 K PIC X OCCURS 2.
       01 I PIC 9 VALUE 1.
       REPORT SECTION.
       RD R-1 CONTROL IS K(FUNCTION MOD (I, 10)).
       01 DL TYPE DETAIL LINE PLUS 1.
          05 COLUMN 1 PIC X SOURCE K(1).
       01 FT TYPE CONTROL FOOTING K (FUNCTION MOD (I, 10)) LINE PLUS 1.
          05 COLUMN 1 PIC X SOURCE K(1).
       PROCEDURE DIVISION.
       DECLARATIVES.
       CF-S SECTION.
           USE BEFORE REPORTING FT.
       CF-P.
           DISPLAY "CF " K(1) " " K(2) " " I
           IF I = 1
               MOVE 2 TO I
           ELSE
               MOVE 1 TO I
           END-IF.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           MOVE "A" TO K(1)
           MOVE "Z" TO K(2)
           OPEN OUTPUT RPT
           INITIATE R-1
           GENERATE DL
           GENERATE DL
           MOVE "B" TO K(1)
           GENERATE DL
           DISPLAY "GENERATE " K(1) " " K(2) " " I
           TERMINATE R-1
           DISPLAY "TERMINATE " K(1) " " K(2) " " I
           CLOSE RPT
           STOP RUN.
