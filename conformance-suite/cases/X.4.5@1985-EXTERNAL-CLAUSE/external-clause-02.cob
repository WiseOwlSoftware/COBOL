      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-X_4_5_4-2
      *> rules: [1985-GR-X.4.5.4-2]
      *> accept: [85]
      *>---
      *> §1985:X.4.5.4 GR2 (THE EXTERNAL CLAUSE). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SHARED-REC EXTERNAL.
           05  SR-A PIC X(3).
           05  SR-B PIC X(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABCDEF" TO SHARED-REC.
           CALL "SUBPROG".
           DISPLAY SHARED-REC.
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SHARED-REC EXTERNAL PIC X(6).
       01  ALT-REC REDEFINES SHARED-REC.
           05  ALT-1 PIC X(2).
           05  ALT-2 PIC X(4).
       PROCEDURE DIVISION.
       SUB-PARA.
           DISPLAY ALT-2.
           MOVE "ZZ" TO ALT-1.
           EXIT PROGRAM.
       END PROGRAM SUBPROG.
       END PROGRAM MAINPROG.
      *>--- test
      *> id: pb5996-external-record-size-disagrees
      *> rules: [1985-GR-X.4.5.4-2]
      *> portable: unverified
      *>---
      *> kb/Work PB5996 - §1985:X.4.5.4 GR2: "Within a run unit, if two
      *>   or more programs describe the same external data record, each
      *>   record-name of the associated record description entries must
      *>   be the same and the records must define the same number of
      *>   standard data format characters" (cite.py: OK). EXTA and EXTB
      *>   are one compilation group and describe the external record
      *>   EXT-R at 10 and at 100 characters, so the run unit they form
      *>   breaks the rule, and WiseOwl refuses it at the second
      *>   description (line 40) with COBOL7735. A compiler that accepts
      *>   it shares one record of one size between two programs that
      *>   address it at two sizes. §2002:13.16.20.3 GR4 and
      *>   §2014:13.18.22.3 GR4 say "the records shall define the same
      *>   number of bytes" (cite.py: OK), so 2002 and 2014 refuse it too;
      *>   at 2023 the rule is checked at run time,
      *>   EC-EXTERNAL-FORMAT-CONFLICT (§2023:14.8.4.3), and
      *>   conformance:ec_external_format_conflict is that test. The
      *>   legal side, two layouts of one size and a complete REDEFINES,
      *>   is conformance:1985-GR-X_4_5_4-2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXT5996A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  EXT-R IS EXTERNAL PIC X(10).
       PROCEDURE DIVISION.
       P0.
           MOVE ALL "A" TO EXT-R.
           CALL "EXT5996B".
           STOP RUN.
       END PROGRAM EXT5996A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXT5996B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  EXT-R IS EXTERNAL PIC X(100).
       PROCEDURE DIVISION.
       P1.
           MOVE ALL "B" TO EXT-R.
           EXIT PROGRAM.
       END PROGRAM EXT5996B.
      *>--- test
      *> id: g85_bf31_07
      *> rules: [1985-GR-X.4.5.4-3]
      *> portable: unverified
      *>---
      *> §1985:X.4.5.4 GR3 - "Use of the EXTERNAL clause does not imply
      *> that the associated file-name or data-name is a global name."
      *> REFUSAL, the rule's witness (kb/Work PB5783, although the
      *> row is a GR). BF31-XREC is EXTERNAL but not GLOBAL in MAIN, so
      *> the contained N, which does not describe it, has no
      *> declaration of the name: its DISPLAY BF31-XREC must be
      *> refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF3107.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  BF31-XREC EXTERNAL PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "OUTER" TO BF31-XREC.
           CALL "G85BF3107N".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF3107N.
       PROCEDURE DIVISION.
       N-PARA.
           DISPLAY BF31-XREC.
           EXIT PROGRAM.
       END PROGRAM G85BF3107N.
       END PROGRAM G85BF3107.
      *>--- test
      *> id: g85_bf24_05
      *> rules: [1985-GR-X.4.5.4-4]
      *> accept: [85]
      *>---
      *> §1985:X.4.5.4 GR4 - "The file connector associated with this
      *> description entry is an external file connector." G85BF2405
      *> and its contained G85BF2405S each give EF the EXTERNAL clause,
      *> so both entries name ONE connector; its open mode is that one
      *> connector's state. Each program has its own FILE STATUS item.
      *>   caller OPEN OUTPUT -> MAIN-OPEN=00, WRITE MAIN-OPN01;
      *>   contained program (no OPEN of its own) WRITEs SUB-WRT-02
      *>   -> SUB-WRITE=00, then CLOSEs -> SUB-CLOSE=00;
      *>   caller OPEN INPUT -> MAIN-OPEN2=00: the contained CLOSE
      *>   closed the caller's connector (an open connector would give
      *>   41, §1985:VII.1.3.5);
      *>   caller READs MAIN-R1=MAIN-OPN01 and the contained program
      *>   READs the next record, SUB-R2=SUB-WRT-02;
      *>   caller CLOSE -> MAIN-CLOSE=00.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF2405.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EF ASSIGN TO "g85bf2405.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST-M.
       DATA DIVISION.
       FILE SECTION.
       FD  EF IS EXTERNAL.
       01  EF-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  ST-M PIC XX.
       01  STEP PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT EF.
           DISPLAY "MAIN-OPEN=" ST-M.
           MOVE "MAIN-OPN01" TO EF-REC.
           WRITE EF-REC.
           CALL "G85BF2405S" USING STEP.
           OPEN INPUT EF.
           DISPLAY "MAIN-OPEN2=" ST-M.
           READ EF AT END DISPLAY "MAIN-EOF".
           DISPLAY "MAIN-R1=" EF-REC.
           MOVE 2 TO STEP.
           CALL "G85BF2405S" USING STEP.
           CLOSE EF.
           DISPLAY "MAIN-CLOSE=" ST-M.
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF2405S.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EF ASSIGN TO "g85bf2405.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST-S.
       DATA DIVISION.
       FILE SECTION.
       FD  EF IS EXTERNAL.
       01  EF-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  ST-S PIC XX.
       LINKAGE SECTION.
       01  STEP PIC 9.
       PROCEDURE DIVISION USING STEP.
       S-PARA.
           IF STEP = 1
               MOVE "SUB-WRT-02" TO EF-REC
               WRITE EF-REC
               DISPLAY "SUB-WRITE=" ST-S
               CLOSE EF
               DISPLAY "SUB-CLOSE=" ST-S
           ELSE
               READ EF AT END DISPLAY "SUB-EOF"
               END-READ
               DISPLAY "SUB-R2=" EF-REC.
           EXIT PROGRAM.
       END PROGRAM G85BF2405S.
       END PROGRAM G85BF2405.
      *>--- test
      *> id: 1985-SR-X_4_5_3-1
      *> rules: [1985-SR-X.4.5.3-1]
      *> portable: unverified
      *>---
      *> §1985:X.4.5.3 SR1 (THE EXTERNAL CLAUSE). A refusal: the rule
      *> forbids line 7 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL2404 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. EXTLNK.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01  W-ITEM PIC X(4) VALUE "OK".
000600 LINKAGE SECTION.
000700 01  L-ITEM EXTERNAL PIC X(4).
000800 PROCEDURE DIVISION.
000900 MAIN-PARA.
001000     DISPLAY W-ITEM.
001100     STOP RUN.
      *>--- test
      *> id: 1985-SR-X_4_5_3-2
      *> rules: [1985-SR-X.4.5.3-2]
      *> portable: unverified
      *>---
      *> §1985:X.4.5.3 SR2 (THE EXTERNAL CLAUSE). A refusal: the rule
      *> forbids line 7 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL2159 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXTDUP.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  EXT-A EXTERNAL PIC X(4).
       01  EXT-A EXTERNAL PIC X(4).
       PROCEDURE DIVISION.
       P1.
           DISPLAY "OK".
           STOP RUN.
      *>--- test
      *> id: 1985-SR-X_4_5_3-3
      *> rules: [1985-SR-X.4.5.3-3]
      *> portable: unverified
      *>---
      *> §1985:X.4.5.3 SR3 (THE EXTERNAL CLAUSE). A refusal: the rule
      *> forbids line 6 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL0900 there; a compiler that accepts it fails.
      *> Placed from written and run by the 1985 audit's drafts pass (a
      *> draft that mismatched on an older build, re-run to MATCH with
      *> its expectation unchanged, witnesses-85g) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXTVAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  EXT-REC EXTERNAL.
           05  EXT-FLD PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY EXT-FLD.
           STOP RUN.
