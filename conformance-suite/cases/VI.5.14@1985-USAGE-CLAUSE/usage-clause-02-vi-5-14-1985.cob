      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-SR-VI_5_14_3-5
      *> rules: [1985-SR-VI.5.14.3-5]
      *> portable: unverified
      *>---
      *> §1985:VI.5.14.3 SR5 (THE USAGE CLAUSE). A refusal: the rule
      *> forbids line 14 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL0809 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IDXREF.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TBL.
           05  ELT PIC X OCCURS 5 TIMES INDEXED BY XI.
       01  IX USAGE IS INDEX.
       01  N PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       P1.
           SET XI TO 3.
           SET IX TO XI.
           MOVE IX TO N.
           DISPLAY N.
           STOP RUN.
      *>--- test
      *> id: pb5188_index_data_item_function_argument_refused_at_85
      *> rules: [1985-SR-VI.5.14.3-5]
      *> portable: unverified
      *>---
      *> kb/Work PB5188. §1985:VI.5.14.3 SR5: "An index data item can be
      *> referenced explicitly only in a SEARCH or SET statement, a
      *> relation condition, the USING phrase of a Procedure Division
      *> header, or the USING phrase of a CALL statement." An intrinsic
      *> function argument is none of them, so FUNCTION ORD-MAX (IX IY)
      *> and FUNCTION LENGTH (IX) are refused at 85 (COBOL6979, lines 30
      *> and 32). COBOL-2002 adds "an intrinsic function argument" to
      *> the list (§2002:13.16.58.2 SR9; §2023:13.18.60.3 SR10), where
      *> the program is legal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5188F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TBL.
           05  ELT PIC X OCCURS 5 TIMES INDEXED BY XI.
       01  IX USAGE IS INDEX.
       01  IY USAGE IS INDEX.
       01  N PIC 99 VALUE 0.
       PROCEDURE DIVISION.
       P1.
           SET XI TO 3.
           SET IX TO XI.
           SET IY TO XI.
           COMPUTE N = FUNCTION ORD-MAX (IX IY).
           DISPLAY N.
           COMPUTE N = FUNCTION LENGTH (IX).
           DISPLAY N.
           STOP RUN.
      *>--- test
      *> id: 1985-SR-VI_5_14_3-6
      *> rules: [1985-SR-VI.5.14.3-6]
      *> portable: unverified
      *>---
      *> §1985:VI.5.14.3 SR6 (THE USAGE CLAUSE). A refusal: the rule
      *> forbids line 5 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL0881 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. TIDX.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01  IX PICTURE 9 USAGE IS INDEX.
000600 PROCEDURE DIVISION.
000700 P1.
000800     DISPLAY "OK".
000900     STOP RUN.
      *>--- test
      *> id: pb5189-sync-index-item-1985
      *> rules: [1985-SR-VI.5.14.3-6]
      *> portable: unverified
      *>---
      *> kb/Work PB5189 - §1985:VI.5.14.3 SR6 (cite.py --check OK): "The BLANK
      *> WHEN ZERO, JUSTIFIED, PICTURE, SYNCHRONIZED, and VALUE clauses must not
      *> be specified for data items whose usage is INDEX." The other four are
      *> refused at every edition; SYNCHRONIZED was not. §1985:VI.5.14.4 GR1
      *> hands a group's USAGE down to its elementary items, so the clause on a
      *> subordinate of a USAGE INDEX group is on an item whose usage is INDEX.
      *> From 2002 the clause is legal there (pb5189_sync_index_item_2002).
      *> Fails if: the program compiles at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5189DIR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  IX USAGE IS INDEX SYNCHRONIZED.
       PROCEDURE DIVISION.
       P1.
           STOP RUN.
      *>--- test
      *> id: pb5189-sync-inherited-index-item-1985
      *> rules: [1985-SR-VI.5.14.3-6]
      *> portable: unverified
      *>---
      *> kb/Work PB5189 - §1985:VI.5.14.3 SR6 (cite.py --check OK): "The BLANK
      *> WHEN ZERO, JUSTIFIED, PICTURE, SYNCHRONIZED, and VALUE clauses must not
      *> be specified for data items whose usage is INDEX." The other four are
      *> refused at every edition; SYNCHRONIZED was not. §1985:VI.5.14.4 GR1
      *> hands a group's USAGE down to its elementary items, so the clause on a
      *> subordinate of a USAGE INDEX group is on an item whose usage is INDEX.
      *> From 2002 the clause is legal there (pb5189_sync_index_item_2002).
      *> Fails if: the program compiles at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5189INH.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G USAGE INDEX.
           05  J SYNC LEFT.
       PROCEDURE DIVISION.
       P1.
           STOP RUN.
