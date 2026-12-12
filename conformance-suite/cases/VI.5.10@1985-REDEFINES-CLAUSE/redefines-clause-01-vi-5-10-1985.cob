      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g85_bf09_03
      *> rules: [1985-FMT-VI.5.10.2]
      *> accept: [85]
      *>---
      *> §1985:VI.5.10.2 - the format "level-number [data-name-1 |
      *> FILLER] REDEFINES data-name-2": the subject may be a data-name,
      *> FILLER, or omitted (the brackets are optional), at level 05 and
      *> at level 01.
      *>   cite.py: OK  §1985:VI.5.10.2 "Level-number, data-name-1, and
      *>     FILLER are not part of the REDEFINES clause"
      *> DERIVATION. W is ABCDEF. The unnamed 05 REDEFINES W puts W-MID
      *> on its 3rd and 4th characters: CD. The FILLER REDEFINES W puts
      *> W-HEAD on its first three: ABC. The unnamed 01 REDEFINES NUMS
      *> (4321) splits it into NUM-HI 43 and NUM-LO 21. MOVE "XY" TO
      *> W-MID changes W to ABXYEF. A compiler that refuses a
      *> subject-less REDEFINES fails to translate; one that allocates
      *> the redefinition elsewhere shows other characters.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF0903.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  AREA-1.
           05  W PIC X(6) VALUE "ABCDEF".
           05  REDEFINES W.
               10  PIC X(2).
               10  W-MID PIC X(2).
               10  PIC X(2).
           05  FILLER REDEFINES W.
               10  W-HEAD PIC X(3).
               10  PIC X(3).
       01  NUMS PIC 9(4) VALUE 4321.
       01  REDEFINES NUMS.
           05  NUM-HI PIC 99.
           05  NUM-LO PIC 99.
       01  NUM-HI-E PIC Z9.
       01  NUM-LO-E PIC Z9.
       PROCEDURE DIVISION.
       P1.
           DISPLAY W-MID.
           DISPLAY W-HEAD.
           MOVE NUM-HI TO NUM-HI-E
           MOVE NUM-LO TO NUM-LO-E
           DISPLAY NUM-HI-E " " NUM-LO-E.
           MOVE "XY" TO W-MID.
           DISPLAY W.
           EXIT PROGRAM.
       END PROGRAM G85BF0903.
      *>--- test
      *> id: pb6888-redefines-record-size-85
      *> rules: [1985-GR-VI.5.10.4-1]
      *> accept: [85]
      *>---
      *> §1985:VI.5.10.4 GR1: "Storage allocation starts at
      *> data-name-2"
      *> §1985:VII.1.3.5: "The input-output statement is successfully
      *> executed and no further information is available"
      *> A redefinition starts at the storage of the item it
      *> redefines and adds none: the three record descriptions of F
      *> each occupy four positions, so the three records written
      *> through F are read back through a four-position record of G
      *> as 12AB, 56CD and EFGH, and then the end of the file.
      *> Sibling of the withdrawn pb3256_fd_record_size_redefiners_add_nothing_85
      *> (kb/Work PB6880, PB6883, PB6888), with no critical I-O
      *> status: every I-O statement it runs is successful or an
      *> at end condition, so nothing is left to the implementor
      *> action after a critical status (§1985:VII.1.3.5).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6888RD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB6888RD.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
           SELECT G ASSIGN TO "PB6888RD.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS GS.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  RA PIC X(4).
       01  RG.
           05 RG-1 PIC 99.
           05 RG-1X REDEFINES RG-1 PIC XX.
           05 RG-2 PIC XX.
       01  RC.
           05 CA PIC X(4).
           05 CR REDEFINES CA PIC X(4).
           05 CB REDEFINES CA.
              10 CB-1 PIC X(2).
              10 CB-2 PIC X(2).
       FD  G.
       01  GR PIC X(4).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       01  GS PIC XX.
       PROCEDURE DIVISION.
       P0.
           OPEN OUTPUT F.
           MOVE "12AB" TO RA.
           WRITE RA.
           MOVE 56 TO RG-1.
           MOVE "CD" TO RG-2.
           WRITE RG.
           MOVE "EFGH" TO CA.
           WRITE RC.
           CLOSE F.
           DISPLAY "WRITTEN " FS.
           OPEN INPUT G.
           READ G AT END DISPLAY "EOF-1".
           DISPLAY "R1 " GS " " GR.
           READ G AT END DISPLAY "EOF-2".
           DISPLAY "R2 " GS " " GR.
           READ G AT END DISPLAY "EOF-3".
           DISPLAY "R3 " GS " " GR.
           READ G AT END DISPLAY "AT END " GS.
           CLOSE G.
           EXIT PROGRAM.
       END PROGRAM PB6888RD.
      *>--- test
      *> id: g85_redef_sign_views
      *> rules: [1985-GR-VI.5.10.4-2]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB6904: NOT PORTABLE. The expected output reads a
      *> signed item whose SIGN clause is absent or not SEPARATE: "the
      *> implementor will define the position and representation of the
      *> operational sign" (§1985:VI.5.12.4 GR4), so what a DISPLAY, a
      *> REDEFINES view or a byte copy shows of it is the
      *> implementor's. No portable program observes the expected
      *> lines, so the test stays out of the portable suite and WiseOwl
      *> alone runs it.
      *> §1985:VI.5.10.4 GR2 - "the data-name associated with any of
      *>   those data description entries can be used to reference
      *>   that character position". An unsigned view of the storage
      *>   of a signed view is therefore a view of the characters
      *>   the signed MOVE wrote, sign included.
      *> §1985:VI.6.3.1.2 - an unsigned numeric item is numeric
      *>   "only if the content is numeric and an operational sign
      *>   is not present". After MOVE -3 TO FS the operational
      *>   sign is present in the position FA shares, so FA is NOT
      *>   NUMERIC. The pair FA/FS and the pair GA/GS (with a third,
      *>   alphanumeric view GX) must answer alike: the answer is
      *>   fixed by the characters, never by whether another view
      *>   exists. After MOVE "0003" TO GX no sign is present and
      *>   GA is NUMERIC with GS = 3. Each leg fails if a pair of
      *>   views is served by one typed field that ignores the sign.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REDEFSIGN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FA PIC 9(4) VALUE 0.
       01 FS REDEFINES FA PIC S9(4).
       01 GA PIC 9(4) VALUE 0.
       01 GS REDEFINES GA PIC S9(4).
       01 GX REDEFINES GA PIC X(4).
       PROCEDURE DIVISION.
       P0.
           MOVE -3 TO FS.
           IF FA NUMERIC DISPLAY "FA NUMERIC"
              ELSE DISPLAY "FA NOT NUMERIC".
           IF FS = -3 DISPLAY "FS IS -3" ELSE DISPLAY "FS NOT -3".
           MOVE -3 TO GS.
           IF GA NUMERIC DISPLAY "GA NUMERIC"
              ELSE DISPLAY "GA NOT NUMERIC".
           IF GS = -3 DISPLAY "GS IS -3" ELSE DISPLAY "GS NOT -3".
           MOVE "0003" TO GX.
           IF GA NUMERIC DISPLAY "GA NUMERIC" ELSE
              DISPLAY "GA NOT NUMERIC".
           IF GS = 3 DISPLAY "GS IS 3" ELSE DISPLAY "GS NOT 3".
           EXIT PROGRAM.
       END PROGRAM REDEFSIGN.
      *>--- test
      *> id: 1985-SR-VI_5_10_3-4
      *> rules: [1985-SR-VI.5.10.3-4]
      *> portable: unverified
      *>---
      *> §1985:VI.5.10.3 SR4 (THE REDEFINES CLAUSE). A refusal: the rule
      *> forbids line 8 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL2739 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDREDEF.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CD-IN FOR INPUT.
       01  CD-REC1 PIC X(87).
       01  CD-REC2 REDEFINES CD-REC1 PIC X(87).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK".
           STOP RUN.
      *>--- test
      *> id: g85_f09_01
      *> rules: [1985-SR-VI.5.10.3-8, 1985-SR-VI.5.10.3-10, 1985-SR-VI.5.10.3-12]
      *> accept: [85]
      *>---
      *> §1985:VI.5.10.3 SR8 - two redefinitions (RD1, RD2) of ORIG,
      *>   both naming ORIG, the entry that originally defined the
      *>   area: "Multiple redefinitions of the same character
      *>   positions are permitted." Lines SR8-* pin it.
      *> §1985:VI.5.10.3 SR10 - TGT REDEFINES SRC with SRC's own
      *>   level-10 subordinates between them; only an entry with a
      *>   level-number numerically LOWER than 05 is barred there.
      *>   Lines SR10-* pin it.
      *> §1985:VI.5.10.3 SR12 (level-2 text, legal at 85) - "In
      *>   level 2, data-name-2 may be subordinate to an entry which
      *>   contains a REDEFINES clause": Q3 REDEFINES Q2, and Q2 is
      *>   subordinate to Q, which REDEFINES P. Lines SR12-* pin it.
      *> Values follow §1985:VI.5.10.4 GR1 (storage starts at
      *>   data-name-2) and GR2 (any of the names references the
      *>   shared positions). A compiler that refuses any of the
      *>   three forms, or lays a redefinition anywhere but over its
      *>   data-name-2, fails a line below.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F0901.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W8.
           05  ORIG          PIC X(4) VALUE "1234".
           05  RD1 REDEFINES ORIG PIC 9(4).
           05  RD2 REDEFINES ORIG.
               10  RD2A      PIC XX.
               10  RD2B      PIC XX.
           05  AFTER8        PIC XX VALUE "ZZ".
       01  W10.
           05  SRC.
               10  SRC1      PIC XX VALUE "AB".
               10  SRC2      PIC XX VALUE "CD".
           05  TGT REDEFINES SRC PIC X(4).
       01  W12.
           05  P             PIC X(6) VALUE "PQRSTU".
           05  Q REDEFINES P.
               10  Q1        PIC XX.
               10  Q2        PIC X(4).
               10  Q3 REDEFINES Q2.
                   15  Q3A   PIC X.
                   15  Q3B   PIC X(3).
       01  RD1-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE RD1 TO RD1-E
           DISPLAY "SR8-RD1=" RD1-E " RD2A=" RD2A " RD2B=" RD2B.
           ADD 1 TO RD1.
           DISPLAY "SR8-ORIG=" ORIG " RD2B=" RD2B " AFTER=" AFTER8.
           DISPLAY "SR10-TGT=" TGT.
           MOVE "WXYZ" TO TGT.
           DISPLAY "SR10-SRC1=" SRC1 " SRC2=" SRC2.
           DISPLAY "SR12-Q1=" Q1 " Q2=" Q2 " Q3A=" Q3A " Q3B=" Q3B.
           MOVE "9" TO Q3A.
           DISPLAY "SR12-P=" P.
           EXIT PROGRAM.
       END PROGRAM G85F0901.
