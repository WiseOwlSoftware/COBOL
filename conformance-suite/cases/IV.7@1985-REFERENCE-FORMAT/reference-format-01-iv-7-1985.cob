      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-IV_7_1-p1
      *> rules: [1985-GR-IV.7.1-p1, 1985-GR-IV.7.2.2-p3, 1985-GR-IV.7.2.4-p1, 1985-SR-IV.7.1-p2, 1985-SR-IV.7.2-p2, 1985-SR-IV.7.2-p3, 1985-SR-IV.7.2-p7, 1985-SR-IV.7.2-p8, 1985-SR-IV.7.2.1-p1, 1985-SR-IV.7.2.2-p1]
      *> accept: [85]
      *>---
      *> §1985:IV.7.1 p1; §1985:IV.7.2.2 p3; §1985:IV.7.2.4 p1;
      *> §1985:IV.7.1 p2; §1985:IV.7.2 p2; §1985:IV.7.2 p3; §1985:IV.7.2
      *> p7; §1985:IV.7.2 p8; §1985:IV.7.2.1 p1; §1985:IV.7.2.2 p1
      *> (REFERENCE FORMAT). An output test: the program must translate
      *> and run at 85 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from written and run by the
      *> PB5453 reader of lineage-reads-1985/s-07.json by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
ZZ0001 PROGRAM-ID. P08RF.
ab*/$%* 1985 IV.7.2: sequence area any chars, any order (7.2.1);
000050* blank, comment and continuation lines (7.2.2-7.2.4).
000050 
000050 DATA DIVISION.
       WORKING-STORAGE SECTION.
<>{}[] 01 LONG-DATA-NAME-ONE PIC X(5) VALUE "WORD1".
       01 W-SPLIT PIC X(39) VALUE "ABCDEFGHIJABCDEFGHIJABCDEFGHIJABCDEFG
       
      *COMMENT BETWEEN CONTINUED AND CONTINUATION LINES !@#
      -    "YZ".
       01 W-TRAIL PIC X(39) VALUE "AB                                   
      -    "CD".
       01 W-PIC PIC 9(
      -    3) VALUE 12
      -    3.
       01  W-PIC-E PIC ZZ9.
       PROCEDURE DIVISION.
      /PAGE-EJECT COMMENT LINE: ANY CHARS ~`^ NOT SYNTAX CHECKED IF ((
       MAIN-P.
           DIS
      -    PLAY "1 " LONG-DATA-NAME-
      -    ONE.
           DISPLAY "2 " W-SPLIT.
           DISPLAY "3 [" W-TRAIL "]".
           MOVE W-PIC TO W-PIC-E
           DISPLAY "4 " W-PIC-E.
           MOVE W-PIC TO W-PIC-E
           DISPLAY "5 " LONG-DATA-NAME-ONE
               W-PIC-E
           W-PIC-E.
           EXIT PROGRAM.
       END PROGRAM P08RF.
      *>--- test
      *> id: 1985-GR-IV_7_4-p3
      *> rules: [1985-GR-IV.7.4-p3]
      *> accept: [85]
      *>---
      *> §1985:IV.7.4 p3 (REFERENCE FORMAT). An output test: the program
      *> must translate and run at 85 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the PB5453 reader of lineage-reads-1985/s-08.json by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * 1985-GR-IV.7.4-p3 / SR-IV.7.4-p4: entries that begin with the
      * level indicators FD, SD, CD, RD, each in area A followed by a
      * space and the subject name. Expect: FD SD CD RD
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LVLIND.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "LVLINDF".
           SELECT S ASSIGN TO "LVLINDS".
           SELECT P ASSIGN TO "LVLINDP".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 FR PIC X(2).
       SD S.
       01 SR PIC X(2).
       FD P
           REPORT IS RP.
       WORKING-STORAGE SECTION.
       01 W PIC X(2) VALUE "SD".
       COMMUNICATION SECTION.
       CD CI FOR INPUT.
       01 CI-R.
           02 CI-Q PIC X(2) VALUE "CD".
           02 FILLER PIC X(85).
       REPORT SECTION.
       RD RP.
       01 DL TYPE DETAIL LINE PLUS 1.
           02 COLUMN 1 PIC X(2) VALUE "RD".
       PROCEDURE DIVISION.
       P1.
           DISPLAY "FD " W " " CI-Q " RD".
           EXIT PROGRAM.
       END PROGRAM LVLIND.
      *>--- test
      *> id: pb5924-division-order-85
      *> rules: [1985-SR-IV.7.1-p3]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:IV.7.1 (cite.py: OK): "The divisions of a COBOL source program must be ordered as follows"
      *> The Data Division precedes the Environment Division: refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DIVORDER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W  PIC 9 VALUE 1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. X.
       PROCEDURE DIVISION.
       P1.
           DISPLAY W.
           STOP RUN.
      *>--- test
      *> id: pb5924-reference-format-85
      *> rules: [1985-SR-IV.7.1-p3]
      *> accept: [85]
      *> portable: unverified
      *> main: yes
      *>---
      *> kb/Work PB6904: NOT PORTABLE. The test DISPLAYs a numeric item
      *> as it is, and "Any conversion of data required between
      *> literal-1 or the data item referenced by identifier-1 and the
      *> hardware device is defined by the implementor"
      *> (§1985:VI.6.10.4 GR1), so the form of the digits is the
      *> implementor's. The test puts program text past column 72, and
      *> "Area B occupies a finite number of character positions
      *> specified by the implementor" (§1985:C.2 item 7), so where
      *> margin R lies is the implementor's. No portable program
      *> observes the expected lines, so the test stays out of the
      *> portable suite and WiseOwl alone runs it.
      *> kb/Work PB5924. §1985:IV.7.1 (cite.py: OK): "Each division must be written according to the rules for the reference format"
      *> Every division in reference format: sequence numbers in 1-6, program-identification text in
      *> 73-80, comment and page-eject lines, and a nonnumeric literal continued with a hyphen.
000100 IDENTIFICATION DIVISION.                                         REFFMT01
A#Z9 x PROGRAM-ID. REFFMT.                                              REFFMT02
000300* A COMMENT LINE: MOVE 1 TO NOWHERE.                              REFFMT03
000400 ENVIRONMENT DIVISION.                                            REFFMT04
000500 CONFIGURATION SECTION.                                           REFFMT05
000600 SOURCE-COMPUTER. ANY-COMPUTER.                                   REFFMT06
000700 DATA DIVISION.                                                   REFFMT07
000800 WORKING-STORAGE SECTION.                                         REFFMT08
000900 01  W  PIC X(60) VALUE "CONTINUED-LITERAL-PART-ONE-              IDCOLS73
001000-    "AND-TWO".                                                   IDCOLS74
001100 01  N  PIC 9(3)                                                  XXXXXXXX
001200         VALUE 123.                                               99999999
001300/PAGE EJECT COMMENT LINE                                          REFFMT13
001400 PROCEDURE DIVISION.                                              REFFMT14
001500 P1.                                                              REFFMT15
001600     DISPLAY W.                                                   DISPLAY 
001700     DISPLAY N.                                                   STOP RUN
001800     STOP RUN.                                                    REFFMT18
      *>--- test
      *> id: 1985-SR-IV_7_2-p10
      *> rules: [1985-SR-IV.7.2-p10, 1985-SR-IV.7.2-p6]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB6904: NOT PORTABLE. The test puts program text past
      *> column 72, and "Area B occupies a finite number of character
      *> positions specified by the implementor" (§1985:C.2 item 7), so
      *> where margin R lies is the implementor's. No portable program
      *> observes the expected lines, so the test stays out of the
      *> portable suite and WiseOwl alone runs it.
      *> §1985:IV.7.2 p10; §1985:IV.7.2 p6 (REFERENCE FORMAT). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Its expected outcome rests on the implementor's
      *> determination DOC-A.1-158 (margin R is immediately to the right
      *> of character position 72; area B ends at 72), not on the rule
      *> alone. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-07.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P09AR.
      * 1985 IV.7.2 margins and areas: area A = 8-11, area B from
      * 12 to margin R (72); cols 73-80 are past margin R.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(4) VALUE "AAAA".
       01 G.
              05 B PIC X(4) VALUE "BBBB".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "1 " A                                               "Z".
           EXIT PROGRAM.
       END PROGRAM P09AR.
      *>--- test
      *> id: 1985-SR-IV_7_2-p4
      *> rules: [1985-SR-IV.7.2-p4]
      *> portable: unverified
      *>---
      *> §1985:IV.7.2 p4 (REFERENCE FORMAT). A refusal: the rule forbids
      *> line 12 of the program below, and WiseOwl refuses it at 85 with
      *> COBOL0001 there; a compiler that accepts it fails. Placed from
      *> written and run by the PB5453 reader of
      *> lineage-reads-1985/s-07.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P09AR.
      * 1985 IV.7.2 margins and areas: area A = 8-11, area B from
      * 12 to margin R (72); cols 73-80 are past margin R.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(4) VALUE "AAAA".
       01 G.
              05 B PIC X(4) VALUE "BBBB".
       PROCEDURE DIVISION.
       MAIN-P.
       *   NOT A COMMENT: ASTERISK IN COL 8.
           STOP RUN.
      *>--- test
      *> id: 1985-SR-IV_7_2-p5
      *> rules: [1985-SR-IV.7.2-p5]
      *> portable: unverified
      *>---
      *> §1985:IV.7.2 p5 (REFERENCE FORMAT). A refusal: the rule forbids
      *> line 12 of the program below, and WiseOwl refuses it at 85 with
      *> COBOL3735 there; a compiler that accepts it fails. Placed from
      *> written and run by the PB5453 reader of
      *> lineage-reads-1985/s-07.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P09AR.
      * 1985 IV.7.2 margins and areas: area A = 8-11, area B from
      * 12 to margin R (72); cols 73-80 are past margin R.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(4) VALUE "AAAA".
       01 G.
              05 B PIC X(4) VALUE "BBBB".
       PROCEDURE DIVISION.
       MAIN-P.
          DISPLAY "1 " A.
           STOP RUN.
