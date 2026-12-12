      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-IV_4_3_8_5_2
      *> rules: [1985-FMT-IV.4.3.8.5.2]
      *> accept: [85]
      *>---
      *> §1985:IV.4.3.8.5.2 (Identifier). An output test: the program
      *> must translate and run at 85 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the witness-drafting pass (a rule the audit never
      *> drafted) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IDENT1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F-ONE ASSIGN TO "IDENT1A.DAT".
           SELECT F-RPT ASSIGN TO "IDENT1B.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  F-ONE.
       01  F-ONE-REC.
           05  TAG-TABLE.
               10  TAG         PIC X(4) OCCURS 3 TIMES.
       FD  F-RPT REPORTS ARE RPT-A RPT-B.
       WORKING-STORAGE SECTION.
       01  WS-REC.
           05  WS-GROUP.
               10  TAG         PIC X(4) OCCURS 3 TIMES.
       01  WS-SUB              PIC 9 VALUE 2.
       01  WS-AMT              PIC 9(3) VALUE ZERO.
       01  WS-SHOW             PIC 9(3) VALUE ZERO.
       01  WS-SHOW-E PIC ZZ9.
       COMMUNICATION SECTION.
       CD  CD-ONE FOR INPUT.
       01  CD-ONE-REC.
           05  TAG-TABLE.
               10  TAG         PIC X(4) OCCURS 3 TIMES.
           05  FILLER          PIC X(75).
       CD  CD-TWO FOR INPUT.
       01  CD-TWO-REC.
           05  TAG-TABLE.
               10  TAG         PIC X(4) OCCURS 3 TIMES.
           05  FILLER          PIC X(75).
       REPORT SECTION.
       RD  RPT-A CONTROL IS FINAL.
       01  TYPE CONTROL FOOTING FINAL LINE PLUS 1.
           05  TOT COLUMN 1    PIC 9(3) SUM WS-AMT.
       RD  RPT-B CONTROL IS FINAL.
       01  TYPE CONTROL FOOTING FINAL LINE PLUS 1.
           05  TOT COLUMN 1    PIC 9(3) SUM WS-AMT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "W1W2W3W4W5W6" TO WS-GROUP.
           MOVE "ABCDEFGHIJKL" TO TAG-TABLE OF CD-ONE.
           MOVE "mnopqrstuvwx" TO TAG-TABLE IN CD-TWO.
           DISPLAY TAG OF CD-ONE (1).
           DISPLAY TAG IN TAG-TABLE IN CD-TWO (3).
           DISPLAY TAG OF TAG-TABLE OF CD-ONE (WS-SUB) (2:2).
           DISPLAY TAG IN CD-TWO-REC OF CD-TWO (WS-SUB + 1) (3:).
           DISPLAY TAG OF WS-GROUP IN WS-REC (2) (1:3).
           DISPLAY FUNCTION UPPER-CASE (TAG OF CD-TWO (1)).
           OPEN OUTPUT F-ONE.
           MOVE "010203040506" TO TAG-TABLE OF F-ONE.
           DISPLAY TAG OF TAG-TABLE IN F-ONE (3) (2:).
           CLOSE F-ONE.
           OPEN OUTPUT F-RPT.
           INITIATE RPT-A RPT-B.
           MOVE 12 TO TOT OF RPT-A.
           MOVE 7 TO TOT IN RPT-B.
           MOVE TOT OF RPT-A TO WS-SHOW.
           MOVE WS-SHOW TO WS-SHOW-E
           DISPLAY WS-SHOW-E.
           MOVE TOT IN RPT-B TO WS-SHOW.
           MOVE WS-SHOW TO WS-SHOW-E
           DISPLAY WS-SHOW-E.
           TERMINATE RPT-A RPT-B.
           CLOSE F-RPT.
           EXIT PROGRAM.
       END PROGRAM IDENT1.
      *>--- test
      *> id: 1985-GR-IV_4_3_8_5_1-p1
      *> rules: [1985-GR-IV.4.3.8.5.1-p1, 1985-SR-IV.4.3.8-p1]
      *> accept: [85]
      *>---
      *> §1985:IV.4.3.8.5.1 p1; §1985:IV.4.3.8 p1 (Identifier). An
      *> output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-05.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * 1985-SR-IV.4.3.8-p1, 1985-GR-IV.4.3.8.5.1-p1: a user-defined
      * name is made unique by qualification, subscripting and
      * reference modification (each form accepted, each resolves).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S05UNIQ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1.
           05  X       PIC X(4) VALUE "AAAA".
           05  T       PIC X(3) OCCURS 3 TIMES.
       01  G2.
           05  X       PIC X(4) VALUE "BBBB".
       77  I           PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       P1.
           MOVE "ONE" TO T OF G1 (1).
           MOVE "TWO" TO T (2).
           MOVE "SIX" TO T IN G1 (3).
           DISPLAY "Q1=" X OF G1.
           DISPLAY "Q2=" X IN G2.
           DISPLAY "S=" T (I).
           DISPLAY "R=" X OF G2 (2:2).
           DISPLAY "SR=" T OF G1 (3) (2:1).
           EXIT PROGRAM.
       END PROGRAM S05UNIQ.
      *>--- test
      *> id: pb5924-identifier-qual-subscript-85
      *> rules: [1985-SR-IV.4.3.8.5.1-p2]
      *> accept: [85]
      *>---
      *> kb/Work PB5924. §1985:IV.4.3.8.5.1 (cite.py: OK): "must be followed by a syntactically correct combination of qualifiers, subscripts, or reference modifiers"
      *> A nonunique table element T is referenced by qualifier + subscript (+ reference modifier);
      *> each combination names exactly one element (or part of one).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IDQS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1.
           05  T  PIC X(3) OCCURS 3 TIMES.
       01  G2.
           05  T  PIC X(3) OCCURS 3 TIMES.
       PROCEDURE DIVISION.
       P1.
           MOVE "ABC" TO T OF G1 (1).
           MOVE "DEF" TO T OF G1 (2).
           MOVE "GHI" TO T OF G1 (3).
           MOVE "JKL" TO T IN G2 (1).
           MOVE "MNO" TO T IN G2 (2).
           MOVE "PQR" TO T IN G2 (3).
           DISPLAY T OF G1 (2) " " T IN G2 (3) " " T OF G2 (1) (2:2).
           DISPLAY G1 " " G2.
           EXIT PROGRAM.
       END PROGRAM IDQS.
      *>--- test
      *> id: pb5924-identifier-subscript-unqualified-85
      *> rules: [1985-SR-IV.4.3.8.5.1-p2]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:IV.4.3.8.5.1 (cite.py: OK): "must be followed by a syntactically correct combination of qualifiers, subscripts, or reference modifiers"
      *> T is not unique; T (2) carries a subscript but no qualifier, so it is not an identifier: refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IDSU.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1.
           05  T  PIC X(3) OCCURS 3 TIMES.
       01  G2.
           05  T  PIC X(3) OCCURS 3 TIMES.
       PROCEDURE DIVISION.
       P1.
           MOVE "ABC" TO T (2).
           STOP RUN.
