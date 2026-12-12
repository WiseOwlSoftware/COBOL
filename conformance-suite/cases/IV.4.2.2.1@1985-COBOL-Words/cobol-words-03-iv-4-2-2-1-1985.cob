      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-SR-IV_4_2_2_1_1-p1
      *> rules: [1985-SR-IV.4.2.2.1.1-p1]
      *> portable: unverified
      *>---
      *> §1985:IV.4.2.2.1.1 p1 (COBOL Words). A refusal: the rule
      *> forbids line 8 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL2773 there; a compiler that accepts it fails.
      *> Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-02.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * s-02 probe: 1985-SR-IV.4.2.2.1-p1 "the hyphen may not appear
      * as the first ... character": -AB as a data-name is refused.
      * CONTROL: w30_legal.cob.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LEADHY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  -AB                  PIC X VALUE "A".
       PROCEDURE DIVISION.
       P0.
           DISPLAY "NO".
           STOP RUN.
      *>--- test
      *> id: pb5924-udw-chars-legal-85
      *> rules: [1985-SR-IV.4.2.2.1.1-p1]
      *> accept: [85]
      *>---
      *> kb/Work PB5924. §1985:IV.4.2.2.1.1 (cite.py: OK): "may not appear as the first or last character"
      *> A user-defined word of letters (either case), digits and inner
      *> hyphens, beginning with a digit, is accepted and resolves.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UDWCHR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A1-B2-C3          PIC X(3) VALUE "ABC".
       01  9TH-ITEM          PIC X(3) VALUE "DEF".
       01  item-x            PIC X(3) VALUE "GHI".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY a1-b2-c3.
           DISPLAY 9TH-ITEM.
           DISPLAY ITEM-X.
           EXIT PROGRAM.
       END PROGRAM UDWCHR.
      *>--- test
      *> id: pb5924-udw-trailing-hyphen-85
      *> rules: [1985-SR-IV.4.2.2.1.1-p1]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:IV.4.2.2.1.1 (cite.py: OK): "may not appear as the first or last character"
      *> A data-name whose last character is a hyphen is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UDWHYP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-ITEM-          PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY WS-ITEM-.
           STOP RUN.
      *>--- test
      *> id: pb5924-udw-underscore-85
      *> rules: [1985-SR-IV.4.2.2.1.1-p1]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:IV.4.2.2.1.1 (cite.py: OK): "may not appear as the first or last character"
      *> The underscore is not in the 1985 set of characters of a
      *> user-defined word: WS_ITEM is refused at --std 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UDWUND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS_ITEM           PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY WS_ITEM.
           STOP RUN.
      *>--- test
      *> id: 1985-SR-IV_4_2_2_1_1-p3
      *> rules: [1985-SR-IV.4.2.2.1.1-p3]
      *> accept: [85]
      *>---
      *> §1985:IV.4.2.2.1.1 p3 (COBOL Words). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-02.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * s-02 probe: 1985-SR-IV.4.2.2.1.1-p3 the disjoint sets are per
      * program "excluding any contained program": a contained program
      * may reuse as another type a word its container uses
      * (§1985:IV.4.2.2.1.1 p3). CONTROL: ds04_data_para.cob.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTER1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ZQ                   PIC X VALUE "O".
       PROCEDURE DIVISION.
       P0.
           DISPLAY ZQ.
           CALL "INNER1".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  P0                   PIC X VALUE "I".
       PROCEDURE DIVISION.
       ZQ.
           DISPLAY P0.
           EXIT PROGRAM.
       END PROGRAM INNER1.
       END PROGRAM OUTER1.
      *>--- test
      *> id: pb5924-udw-duplicate-file-name-85
      *> rules: [1985-SR-IV.4.2.2.1.1-p4]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:IV.4.2.2.1.1 (cite.py: OK): "all user-defined words within a given disjoint set must be unique"
      *> Two files of one name: file-names take no qualifier, so the
      *> duplicate is refused even though no statement names it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UDWDFN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT DUP-FILE ASSIGN TO DISKA.
           SELECT DUP-FILE ASSIGN TO DISKB.
       DATA DIVISION.
       FILE SECTION.
       FD  DUP-FILE.
       01  REC-A             PIC X(10).
       FD  DUP-FILE.
       01  REC-B             PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "NO".
           STOP RUN.
      *>--- test
      *> id: pb5924-udw-duplicate-section-name-85
      *> rules: [1985-SR-IV.4.2.2.1.1-p4]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:IV.4.2.2.1.1 (cite.py: OK): "all user-defined words within a given disjoint set must be unique"
      *> Two sections of one name: a section-name takes no qualifier,
      *> so a PERFORM of it cannot be unique and is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UDWDSN.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       P0.
           PERFORM DUP-SEC.
           STOP RUN.
       DUP-SEC SECTION.
       P1.
           DISPLAY "A".
       DUP-SEC SECTION.
       P2.
           DISPLAY "B".
      *>--- test
      *> id: pb5924-udw-unique-qualified-85
      *> rules: [1985-SR-IV.4.2.2.1.1-p4]
      *> accept: [85]
      *>---
      *> kb/Work PB5924. §1985:IV.4.2.2.1.1 (cite.py: OK): "all user-defined words within a given disjoint set must be unique"
      *> Duplicate data-names and paragraph-names are admitted where
      *> qualification makes each reference unique.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UDWUNQ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1.
           05  F             PIC X VALUE "1".
       01  G2.
           05  F             PIC X VALUE "2".
       PROCEDURE DIVISION.
       S1 SECTION.
       P0.
           PERFORM P1 OF S2.
           DISPLAY F OF G1 F IN G2.
           PERFORM P1.
           EXIT PROGRAM.
       P1.
           DISPLAY "S1-P1".
       S2 SECTION.
       P1.
           DISPLAY "S2-P1".
       END PROGRAM UDWUNQ.
      *>--- test
      *> id: 1985-SR-IV_4_2_2_1_1-p4
      *> rules: [1985-SR-IV.4.2.2.1.1-p4, 1985-SR-IV.4.2.2.1.1-p5]
      *> accept: [85]
      *>---
      *> §1985:IV.4.2.2.1.1 p4; §1985:IV.4.2.2.1.1 p5 (COBOL Words). An
      *> output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-02.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * s-02 probe: 1985-SR-IV.4.2.2.1.1-p4/p5 segment-numbers and
      * level-numbers belong to no disjoint set and need not be
      * unique: segment-number 60 on two sections, a section named 60,
      * a paragraph named 05 beside level-number 05
      * (§1985:IV.4.2.2.1.1 p5).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEGNUM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1.
           05  A1               PIC X VALUE "A".
           05  B1               PIC X VALUE "B".
       PROCEDURE DIVISION.
       60 SECTION.
       05.
           DISPLAY G1.
           PERFORM S1.
           PERFORM S2.
           EXIT PROGRAM.
       S1 SECTION 60.
       P1.
           DISPLAY "S1-60".
       S2 SECTION 60.
       P2.
           DISPLAY "S2-60".
       END PROGRAM SEGNUM.
      *>--- test
      *> id: pb5924-udw-digit-procedure-names-85
      *> rules: [1985-SR-IV.4.2.2.1.1-p5]
      *> accept: [85]
      *>---
      *> kb/Work PB5924. §1985:IV.4.2.2.1.1 (cite.py: OK): "must contain at least one alphabetic character"
      *> Section-names and paragraph-names may be digits only; 0200 and
      *> 200 are different names (IV.4.2.2.1.1.3).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UDWDPN.
       PROCEDURE DIVISION.
       0100 SECTION.
       0110.
           PERFORM 0200.
           PERFORM 200.
           EXIT PROGRAM.
       0200.
           DISPLAY "0200".
       200.
           DISPLAY "200".
       END PROGRAM UDWDPN.
      *>--- test
      *> id: pb5924-udw-no-letter-85
      *> rules: [1985-SR-IV.4.2.2.1.1-p5]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:IV.4.2.2.1.1 (cite.py: OK): "must contain at least one alphabetic character"
      *> A data-name with no letter (1-2-3) is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UDWNOL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  1-2-3             PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY 1-2-3.
           STOP RUN.
      *>--- test
      *> id: pb5924-sysname-legal-85
      *> rules: [1985-SR-IV.4.2.2.1.2-p1]
      *> accept: [85]
      *>---
      *> kb/Work PB5924. §1985:IV.4.2.2.1.2 (cite.py: OK): "each character used in the formation of a system-name"
      *> A computer-name of letters, digits and an inner hyphen is
      *> accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SYSNML.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. IBM-370X9.
       OBJECT-COMPUTER. IBM-370X9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK".
           EXIT PROGRAM.
       END PROGRAM SYSNML.
