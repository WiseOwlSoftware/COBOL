      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-X_5_2_4-9
      *> rules: [1985-GR-X.5.2.4-9]
      *> accept: [85]
      *>---
      *> §1985:X.5.2.4 GR9 (THE CALL STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPGM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9(2) VALUE 5.
       01  B PIC 9(2) VALUE 0.
       01  B-E PIC Z9.
       PROCEDURE DIVISION.
       P1.
           CALL "SUBPGM" USING A B.
           MOVE B TO B-E
           DISPLAY "B=" B-E.
           EXIT PROGRAM.
       END PROGRAM MAINPGM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPGM.
       DATA DIVISION.
       LINKAGE SECTION.
       01  X PIC 9(2).
       01  Y PIC 9(2).
       PROCEDURE DIVISION USING X Y.
       P2.
           ADD X X GIVING Y.
       P3.
           EXIT PROGRAM.
       END PROGRAM SUBPGM.
      *>--- test
      *> id: 1985-SR-X_5_2_3-1
      *> rules: [1985-SR-X.5.2.3-1]
      *> portable: unverified
      *>---
      *> §1985:X.5.2.3 SR1 (THE CALL STATEMENT). A refusal: the rule
      *> forbids line 5 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL1627 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. CALLTST.
000300 PROCEDURE DIVISION.
000400 MAIN-PARA.
000500     CALL 123.
000600     STOP RUN.
      *>--- test
      *> id: 1985-SR-X_5_2_3-2
      *> rules: [1985-SR-X.5.2.3-2]
      *> portable: unverified
      *>---
      *> §1985:X.5.2.3 SR2 (THE CALL STATEMENT). A refusal: the rule
      *> forbids line 11 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL1681 there; a compiler that accepts it fails.
      *> Placed from written and run by the triage of the drafts that
      *> did not match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CALLTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-PROG PIC 9(8) VALUE 12345678.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "START".
           STOP RUN.
       CALL-PARA.
           CALL WS-PROG.
           STOP RUN.
      *>--- test
      *> id: 1985-SR-X_5_2_3-3
      *> rules: [1985-SR-X.5.2.3-3]
      *> portable: unverified
      *>---
      *> §1985:X.5.2.3 SR3 (THE CALL STATEMENT). A refusal: the rule
      *> forbids line 11 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL0900 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CALLER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
           05  GRP.
               10  FLD-A PIC X.
               10  FLD-B PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "SUBPRG" USING GRP.
           STOP RUN.
      *>--- test
      *> id: 1985-SR-X_5_2_3-3-refmod
      *> rules: [1985-SR-X.5.2.3-3]
      *> accept: [85]
      *>---
      *> §1985:X.5.2.3 SR3 admits "an elementary data item" as a USING
      *> operand, and §1985:IV.4.3.8.4.4 GR5 makes the unique data item a
      *> reference modification creates "an elementary data item". WG is a
      *> level 05 group, but WG(1:2) is elementary, so the CALL below is
      *> legal at 85 and the subprogram displays the two characters.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REFMODC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
           05  WG.
               10  WB PIC X(2) VALUE "CD".
               10  WC PIC X(2) VALUE "EF".
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "REFMODS" USING WG(1:2).
           EXIT PROGRAM.
       END PROGRAM REFMODC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REFMODS.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L1 PIC X(2).
       PROCEDURE DIVISION USING L1.
       S.
           DISPLAY "IN SUBP [" L1 "]".
           EXIT PROGRAM.
       END PROGRAM REFMODS.
      *>--- test
      *> id: 1985-SR-X_5_2_3-3-renames
      *> rules: [1985-SR-X.5.2.3-3]
      *> portable: unverified
      *>---
      *> §1985:X.5.2.3 SR3 (THE CALL STATEMENT). A refusal: a USING
      *> operand "must be a level 01 data item, a level 77 data item, or
      *> an elementary data item". W66G is a level 66 item, and
      *> §1985:VI.5.11.4 GR1 makes it, with THROUGH, a group item, so the
      *> CALL below is refused at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RENAMEC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
           05  WA PIC X(2) VALUE "AB".
           05  WB PIC X(2) VALUE "CD".
       66  W66G RENAMES WA THRU WB.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "RENAMES" USING W66G.
           STOP RUN.
      *>--- test
      *> id: 1985-SR-X_5_2_3-4
      *> rules: [1985-SR-X.5.2.3-4]
      *> portable: unverified
      *>---
      *> §1985:X.5.2.3 SR4 (THE CALL STATEMENT). A refusal: the rule
      *> forbids line 8 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL0900 there; a compiler that accepts it fails.
      *> Placed from written and run by the witnesses-85m drafting pass
      *> (a first draft for a 1985 rule no pass had drafted, its
      *> expectation derived from the rule's text and its citations
      *> checked with cite.py) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CALLFN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC X(3) VALUE "abc".
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "SUBFN" USING BY CONTENT FUNCTION UPPER-CASE (W).
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBFN.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L PIC X(3).
       PROCEDURE DIVISION USING L.
       SUB-PARA.
           DISPLAY L.
           EXIT PROGRAM.
       END PROGRAM SUBFN.
       END PROGRAM CALLFN.
