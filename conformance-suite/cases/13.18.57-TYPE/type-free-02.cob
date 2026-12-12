*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1299-two-report-headings
*> rules: [SR-13.18.57.3-13]
*> portable: unverified
*>---
      *> kb/Work PB1299 - ISO 13.18.57.3 SR13: "REPORT HEADING, PAGE HEADING, REPORT FOOTING, and PAGE FOOTING may each appear no more
      *> than once in any given report description."   cite.py: OK  13.18.57.3 13)  (Syntax rules)
      *> Two REPORT HEADING groups: the run-time slot of the type holds one, so the second silently REPLACED the first and its lines were lost.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W12GPB1299TWOREPORTHEADINGS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "W12GPB1299TWOREPORTHEADINGS.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WK PIC 9 VALUE 1.
       01  TB.
           05  TE PIC 9 OCCURS 9 VALUE 1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 10 LINES HEADING 1 FIRST DETAIL 4 FOOTING 8.
       01  D1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE 'A'.
       01  G1 TYPE RH LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE '1'.
       01  G2 TYPE RH LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE '2'.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE RPT.
           STOP RUN.
*>--- test
*> id: pb1299-control-footing-final-and-omitted
*> rules: [SR-13.18.57.3-14]
*> portable: unverified
*>---
      *> kb/Work PB1299 - ISO 13.18.57.3 SR14: "At most one CONTROL HEADING and at most one CONTROL FOOTING may be defined for each
      *> control data item or FINAL of the CONTROL clause for any given report."   cite.py: OK  13.18.57.3 14)  (Syntax rules)
      *> An omitted operand is legal for a one-operand CONTROL clause (SR11) and names FINAL, so it collides with CONTROL FOOTING FINAL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W12GPB1299CONTROLFOOTINGFINALA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "W12GPB1299CONTROLFOOTINGFINALA.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WK PIC 9 VALUE 1.
       01  TB.
           05  TE PIC 9 OCCURS 9 VALUE 1.
       REPORT SECTION.
       RD  R1 CONTROL IS FINAL PAGE LIMIT 10 LINES HEADING 1 FIRST
           DETAIL 4 FOOTING 8.
       01  D1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE 'A'.
       01  G1 TYPE CF FINAL LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE '1'.
       01  G2 TYPE CF LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE '2'.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE RPT.
           STOP RUN.
*>--- test
*> id: pb1299-control-heading-final-and-omitted
*> rules: [SR-13.18.57.3-14]
*> portable: unverified
*>---
      *> kb/Work PB1299 - ISO 13.18.57.3 SR14: "At most one CONTROL HEADING and at most one CONTROL FOOTING may be defined for each
      *> control data item or FINAL of the CONTROL clause for any given report."   cite.py: OK  13.18.57.3 14)  (Syntax rules)
      *> An omitted operand is legal for a one-operand CONTROL clause (SR11) and names FINAL, so it collides with CONTROL HEADING FINAL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W12GPB1299CONTROLHEADINGFINALA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "W12GPB1299CONTROLHEADINGFINALA.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WK PIC 9 VALUE 1.
       01  TB.
           05  TE PIC 9 OCCURS 9 VALUE 1.
       REPORT SECTION.
       RD  R1 CONTROL IS FINAL PAGE LIMIT 10 LINES HEADING 1 FIRST
           DETAIL 4 FOOTING 8.
       01  D1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE 'A'.
       01  G1 TYPE CH FINAL LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE '1'.
       01  G2 TYPE CH LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE '2'.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE RPT.
           STOP RUN.
*>--- test
*> id: pb1299-two-control-footings-same-control
*> rules: [SR-13.18.57.3-14]
*> portable: unverified
*>---
      *> kb/Work PB1299 - ISO 13.18.57.3 SR14: "At most one CONTROL HEADING and at most one CONTROL FOOTING may be defined for each
      *> control data item or FINAL of the CONTROL clause for any given report."   cite.py: OK  13.18.57.3 14)  (Syntax rules)
      *> Two CONTROL FOOTING groups for the control WK: the second replaced the first.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W12GPB1299TWOCONTROLFOOTINGSSA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "W12GPB1299TWOCONTROLFOOTINGSSA.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WK PIC 9 VALUE 1.
       01  TB.
           05  TE PIC 9 OCCURS 9 VALUE 1.
       REPORT SECTION.
       RD  R1 CONTROL IS WK PAGE LIMIT 10 LINES HEADING 1 FIRST
           DETAIL 4 FOOTING 8.
       01  D1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE 'A'.
       01  G1 TYPE CF WK LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE '1'.
       01  G2 TYPE CF WK LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE '2'.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE RPT.
           STOP RUN.
*>--- test
*> id: pb1299-two-control-headings-same-control
*> rules: [SR-13.18.57.3-14]
*> portable: unverified
*>---
      *> kb/Work PB1299 - ISO 13.18.57.3 SR14: "At most one CONTROL HEADING and at most one CONTROL FOOTING may be defined for each
      *> control data item or FINAL of the CONTROL clause for any given report."   cite.py: OK  13.18.57.3 14)  (Syntax rules)
      *> Two CONTROL HEADING groups for the control WK: the second replaced the first.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W12GPB1299TWOCONTROLHEADINGSSA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "W12GPB1299TWOCONTROLHEADINGSSA.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WK PIC 9 VALUE 1.
       01  TB.
           05  TE PIC 9 OCCURS 9 VALUE 1.
       REPORT SECTION.
       RD  R1 CONTROL IS WK PAGE LIMIT 10 LINES HEADING 1 FIRST
           DETAIL 4 FOOTING 8.
       01  D1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE 'A'.
       01  G1 TYPE CH WK LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE '1'.
       01  G2 TYPE CH WK LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE '2'.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE RPT.
           STOP RUN.
*>--- test
*> id: pb1299-no-body-group-headings-and-footings
*> rules: [SR-13.18.57.3-15]
*> portable: unverified
*>---
      *> kb/Work PB1299 - ISO 13.18.57.3 SR15: "Each report description shall include at least one body group."   cite.py: OK  13.18.57.3 15)
      *> A report of REPORT HEADING, PAGE HEADING and PAGE FOOTING has no body group.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W12GPB1299NOBODYGROUPHEADINGSA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "W12GPB1299NOBODYGROUPHEADINGSA.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WK PIC 9 VALUE 1.
       01  TB.
           05  TE PIC 9 OCCURS 9 VALUE 1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 10 LINES HEADING 1 FIRST DETAIL 4 FOOTING 8.
       01  G1 TYPE RH LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE '1'.
       01  G2 TYPE PH LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE '2'.
       01  G3 TYPE PF LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE '3'.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R1.
           CONTINUE.
           TERMINATE R1.
           CLOSE RPT.
           STOP RUN.
*>--- test
*> id: pb1299-no-body-group-report-heading-only
*> rules: [SR-13.18.57.3-15]
*> portable: unverified
*>---
      *> kb/Work PB1299 - ISO 13.18.57.3 SR15: "Each report description shall include at least one body group." A body group is a DETAIL,
      *> CONTROL HEADING or CONTROL FOOTING (SR15).   cite.py: OK  13.18.57.3 15)  (Syntax rules)
      *> A report of one REPORT HEADING has none (SR16 relaxes only the DETAIL, for a summary report).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W12GPB1299NOBODYGROUPREPORTHEA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "W12GPB1299NOBODYGROUPREPORTHEA.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WK PIC 9 VALUE 1.
       01  TB.
           05  TE PIC 9 OCCURS 9 VALUE 1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 10 LINES HEADING 1 FIRST DETAIL 4 FOOTING 8.
       01  G1 TYPE RH LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE '1'.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R1.
           CONTINUE.
           TERMINATE R1.
           CLOSE RPT.
           STOP RUN.
*>--- test
*> id: pb1304-typedef-strong-renames
*> rules: [SR-13.18.57.3-3, GR-13.18.58.4-1]
*> portable: unverified
*>---
*> kb/Work PB1304 - ISO 13.18.57.3 SR3: "If type-name-1 is described with the STRONG phrase, the subject of the entry
*>   shall not be renamed in whole or in part." The RENAMES clauses of a type are part of the type
*>   (13.18.58.4 GR1), so AB of a STRONG T renames, in part, every group defined with T, and the group built from
*>   T is refused (COBOL1532) exactly as a RENAMES written after a strongly-typed record is. The
*>   same would be silently accepted if the cloned aliases skipped the strong-type screen.
*>   cite.py: OK  13.18.57.3 3)  (Syntax rules)
*>   cite.py: OK  13.18.58.4 1)  (General rules)
*> The positive twin is conformance/2002/pb1304_typedef_renames.cob.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB1304N2.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  T TYPEDEF STRONG.
    05  A PIC X.
    05  B PIC X.
    66  AB RENAMES A THRU B.
01  R TYPE T.
PROCEDURE DIVISION.
MAIN-PARA.
    STOP RUN.
*>--- test
*> id: pb1301_strong_type_chain
*> rules: [SR-13.18.57.3-3, SR-13.18.57.3-6]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1301 - STRONG-ness through a TYPE chain is ONE answer.
      *> ISO 13.18.57.4 GR1: 'The effect of the TYPE clause is as though the
      *>   data description identified by type-name-1 had been coded in place
      *>   of the TYPE clause' - so data typed through S2 (01 S2 TYPEDEF TYPE S,
      *>   S STRONG) is described with TYPE S and is strongly typed (8.5.3.1).
      *> Legal here: X1 at level 1 (13.18.57.3 SR6), Y inside a STRONG type
      *>   declaration (SR6 second arm), a MOVE between two S2-typed items, and
      *>   a weak chain over an elementary type (WE TYPEDEF TYPE E).
      *> Expected: AB7 / XYZ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1301CHN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S TYPEDEF STRONG.
          05 SA PIC X.
          05 SB PIC X.
       01 S2 TYPEDEF TYPE S.
       01 X1 TYPE S2.
       01 W TYPEDEF STRONG.
          05 Y TYPE S2.
          05 YC PIC 9.
       01 Z TYPE W.
       01 E TYPEDEF PIC X(3).
       01 WE TYPEDEF TYPE E.
       01 V TYPE WE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "A" TO SA OF X1
           MOVE "B" TO SB OF X1
           MOVE X1 TO Y OF Z
           MOVE 7 TO YC OF Z
           DISPLAY SA OF Y OF Z SB OF Y OF Z YC OF Z
           MOVE "XYZ" TO V
           DISPLAY V
           GOBACK.
END PROGRAM PB1301CHN.
*>--- test
*> id: pb2071-template-redefines-strong-typed-group
*> rules: [SR-13.18.57.3-4]
*> portable: unverified
*>---
      *> kb/Work PB2071 - an UNUSED TYPEDEF template. ISO 13.18.57.3 SR4 (cite.py OK): with a STRONG type-name-1, "the
      *> subject of the entry shall not be implicitly or explicitly redefined in whole or in part". G is the subject of a
      *> TYPE entry naming the STRONG T2, and H redefines it (also ISO 13.18.44.3 SR14, COBOL1697: G is a
      *> strongly-typed group item). No TYPE clause references the template, which has no storage (ISO 13.18.58.4 GR2,
      *> cite.py OK), but a syntax rule binds the source as written (ISO 4.3), so the template is non-conforming. Before
      *> kb/Work PB2071 ResolveRedefines walked the storage forest only, so this compiled clean.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W37BPB2071SR4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T2 IS TYPEDEF STRONG.
          05 TA PIC X(2).
       01 U IS TYPEDEF STRONG.
          05 G TYPE T2.
          05 H REDEFINES G PIC X(2).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "P3".
           STOP RUN.
*>--- test
*> id: pb836-strong-record-implicitly-redefined
*> rules: [SR-13.18.57.3-4]
*> portable: unverified
*>---
      *> kb/Work PB836 - ISO 13.18.57.3 SR4: "If type-name-1 is described with the STRONG phrase, the subject of
      *> the entry shall not be implicitly or explicitly redefined in whole or in part." 13.18.33.4 GR3 makes an
      *> FD's multiple level-1 entries implicit redefinitions of one area, so a STRONG-typed record beside any
      *> other record is refused - by SR4 (COBOL1532, citing 13.18.33.4 GR3), and in EITHER order. The
      *> strong record is SECOND here: before the fix this order drew only 13.18.44.3 SR12, a rule about a
      *> REDEFINES clause the source does not contain, and never SR4.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB836STRG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb836strg.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-OTHER PIC X(4).
       01 F-BIG TYPE T1.
       WORKING-STORAGE SECTION.
       01 T1 IS TYPEDEF STRONG.
          05 A PIC X(4).
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb889-group-usage-over-type
*> rules: [SR-13.18.57.3-5]
*> portable: unverified
*>---
      *> kb/Work PB889 - ISO 13.18.57.3 SR5: "No group item to which the subject of the entry is subordinate
      *> shall contain a GROUP-USAGE, SIGN, or USAGE clause." The TYPE twin of 13.18.49.3 SR9, and the same
      *> missing arm: the walk tested SIGN and USAGE only. Written with the standard's own Format 1 spelling
      *> TYPE TO type-name-1 (13.18.57.2; TO is the optional word). Expected: COBOL1538 naming
      *> 13.18.57.3 SR5, at every edition that has TYPE (2002+).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB889TYGU.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TSRC TYPEDEF.
          05 TN PIC N(4).
       01 OUTER GROUP-USAGE NATIONAL.
          02 INNER TYPE TO TSRC.
       PROCEDURE DIVISION.
           DISPLAY "COMPILED"
           STOP RUN.
