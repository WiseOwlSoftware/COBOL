      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g85_f09_02
      *> rules: [1985-FMT-VI.5.13.2, 1985-GR-VI.5.13.4-1, 1985-GR-VI.5.13.4-2, 1985-GR-VI.5.13.4-8]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB6904: NOT PORTABLE. The test shows storage laid out
      *> by SYNCHRONIZED, whose alignment and slack bytes the
      *> implementor specifies (§1985:VI.5.13.4 GR2: "The specific
      *> positioning is, however, determined by the implementor"). No
      *> portable program observes the expected lines, so the test
      *> stays out of the portable suite and WiseOwl alone runs it.
      *> §1985:VI.5.13 Format 1 - {SYNCHRONIZED|SYNC} [LEFT|RIGHT]:
      *>   all six forms the format grants are written and accepted:
      *>   SYNCHRONIZED (GN), SYNCHRONIZED LEFT (FL), SYNCHRONIZED
      *>   RIGHT (FR), SYNC (SN; §1985:VI.5.13.3 SR2 "SYNC is an
      *>   abbreviation for SYNCHRONIZED"), SYNC LEFT (EN), SYNC
      *>   RIGHT (RN). A compiler refusing one fails to compile this
      *>   program; FMT-* shows FL and FR hold their values.
      *> THE IMPLEMENTOR'S DETERMINATION the layout legs measure
      *>   (docs/CONFORMANCE.md DOC-A.1-195 and DOC-A.1-197): every
      *>   character position is a natural boundary, no positioning
      *>   is performed and no implicit FILLER is generated. A COMP
      *>   PIC 9(3) or 9(4) item is 2 positions (DOC-A.1-205).
      *> §1985:VI.5.13.4 GR1 - "no other data item occupies any of
      *>   the character positions between the leftmost and
      *>   rightmost natural boundaries delimiting this data item":
      *>   after MOVEs into GN and EN the neighbours GA/GC and EA/EZ
      *>   are intact (G1-*, L-*). Its a./b.: G is 4 positions, so
      *>   its redefinition GR is GRA,GRN,GRC and GT follows at 5
      *>   (G1-*, W-*). Its last sentence: ENR REDEFINES the
      *>   elementary EN and covers exactly EN's 2 positions; EZ is
      *>   untouched by MOVE "MN" TO ENR (L-*).
      *> §1985:VI.5.13.4 GR2 - bare SYNCHRONIZED: positioning "is,
      *>   however, determined by the implementor"; under the
      *>   determination GN begins at position 2, so GC is 4 (W-*).
      *> GR3 (LEFT) and GR4 (RIGHT) are NOT claimed: with every
      *>   position a natural boundary they hold for every placement,
      *>   so no leg here can fail for a GR3 or GR4 reason. The L-*
      *>   and R-* legs witness GR1 and GR8 b. (no implicit FILLER).
      *> §1985:VI.5.13.4 GR8 a. and b. - the external-media format
      *>   of SREC and the absence of implicit FILLER: two records
      *>   written through SREC (SYNC item SN) read back through
      *>   SRECX with "A" at 1 and "C" at 4 (F-*), and through SF2,
      *>   whose 4-position record S2REC has no SYNC item, as A/C
      *>   then B/D (F2-*): a pad or transform of the SYNC item on
      *>   the media desynchronises the second SF2 read. An
      *>   implementation aligning a binary item to a 2-position
      *>   boundary inserts FILLER after the 1-position item and
      *>   moves every C/Z/T leg one position right, failing them.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F0902.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "G85F0902.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT SF2 ASSIGN TO "G85F0902.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  SF LABEL RECORDS ARE STANDARD.
       01  SREC.
           05  SA            PIC X.
           05  SN            PIC 9(4) COMP SYNC.
           05  SC            PIC X.
       01  SRECX.
           05  SXA           PIC X.
           05  SXN           PIC XX.
           05  SXC           PIC X.
       FD  SF2 LABEL RECORDS ARE STANDARD.
       01  S2REC.
           05  S2A           PIC X.
           05  S2M           PIC XX.
           05  S2C           PIC X.
       WORKING-STORAGE SECTION.
       01  WG.
           05  G.
               10  GA        PIC X.
               10  GN        PIC 9(4) COMP SYNCHRONIZED.
               10  GC        PIC X.
           05  GR REDEFINES G.
               10  GRA       PIC X.
               10  GRN       PIC XX.
               10  GRC       PIC X.
           05  GT            PIC X(3).
       01  WGR REDEFINES WG.
           05  WRA           PIC X.
           05  FILLER        PIC XX.
           05  WRC           PIC X.
           05  WRT           PIC X(3).
       01  WE.
           05  EA            PIC X VALUE "L".
           05  EN            PIC 9(4) COMP SYNC LEFT.
           05  ENR REDEFINES EN PIC XX.
           05  EZ            PIC X VALUE "Z".
       01  WER REDEFINES WE.
           05  WL1           PIC X.
           05  WL2           PIC XX.
           05  WL3           PIC X.
       01  WRT2.
           05  RA            PIC X VALUE "R".
           05  RN            PIC 9(3) COMP SYNC RIGHT.
           05  RZ            PIC X VALUE "Y".
       01  WRT2R REDEFINES WRT2.
           05  RRA           PIC X.
           05  FILLER        PIC XX.
           05  RRZ           PIC X.
       01  WF.
           05  FA            PIC X VALUE "F".
           05  FL            PIC 9(4) COMP SYNCHRONIZED LEFT.
           05  FR            PIC 9(4) COMP SYNCHRONIZED RIGHT.
           05  FZ            PIC X VALUE "Z".
       01  D4                PIC 9(4).
       01  D4B               PIC 9(4).
       01  D3                PIC 9(3).
       01  EOF-SW            PIC X VALUE "N".
       01  D4-E PIC ZZZ9.
       01  D3-E PIC ZZ9.
       01  D4B-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "A" TO GA.
           MOVE 1234 TO GN.
           MOVE "C" TO GC.
           MOVE "TTT" TO GT.
           MOVE GN TO D4.
           MOVE D4 TO D4-E
           DISPLAY "G1-GN=" D4-E " GRA=" GRA " GRC=" GRC.
           DISPLAY "W-A=" WRA " C=" WRC " T=" WRT.
           MOVE "MN" TO ENR.
           DISPLAY "L-WL2=" WL2 " WL1=" WL1 " WL3=" WL3 " EZ=" EZ.
           MOVE 12 TO EN.
           MOVE EN TO D4.
           MOVE D4 TO D4-E
           DISPLAY "L-EN=" D4-E " EA=" EA " EZ=" EZ.
           MOVE 789 TO RN.
           MOVE RN TO D3.
           MOVE D3 TO D3-E
           DISPLAY "R-RN=" D3-E " RRA=" RRA " RRZ=" RRZ.
           MOVE 1 TO FL.
           MOVE 2 TO FR.
           MOVE FL TO D4.
           MOVE FR TO D4B.
           MOVE D4 TO D4-E
           MOVE D4B TO D4B-E
           DISPLAY "FMT-FL=" D4-E " FR=" D4B-E " FA=" FA " FZ=" FZ.
           OPEN OUTPUT SF.
           MOVE "A" TO SA.
           MOVE 1234 TO SN.
           MOVE "C" TO SC.
           WRITE SREC.
           MOVE "B" TO SA.
           MOVE 5678 TO SN.
           MOVE "D" TO SC.
           WRITE SREC.
           CLOSE SF.
           OPEN INPUT SF.
           READ SF AT END MOVE "Y" TO EOF-SW.
           MOVE SN TO D4.
           MOVE D4 TO D4-E
           DISPLAY "F-EOF=" EOF-SW " A=" SXA " C=" SXC " SN=" D4-E.
           CLOSE SF.
           OPEN INPUT SF2.
           READ SF2 AT END MOVE "Y" TO EOF-SW.
           DISPLAY "F2-1=" S2A " " S2C.
           READ SF2 AT END MOVE "Y" TO EOF-SW.
           DISPLAY "F2-2=" S2A " " S2C " EOF=" EOF-SW.
           CLOSE SF2.
           EXIT PROGRAM.
       END PROGRAM G85F0902.
      *>--- test
      *> id: pb6842_synchronized_items_keep_their_values_85
      *> rules: [1985-FMT-VI.5.13.2, 1985-GR-VI.5.13.4-1, 1985-GR-VI.5.13.4-2, 1985-GR-VI.5.13.4-8]
      *> accept: [85]
      *>---
      *> kb/Work PB6842, the portable witness of g85_f09_02. §1985:VI.5.13.2: the format {SYNCHRONIZED | SYNC}
      *> [LEFT | RIGHT]; §1985:VI.5.13.3 SR2 (cite.py OK): "SYNC is an abbreviation for SYNCHRONIZED". GN is
      *> SYNCHRONIZED, FL SYNCHRONIZED LEFT, FR SYNC RIGHT, SN SYNC: the four forms are written and accepted.
      *> The positions the clause gives an item are the implementor's (§1985:VI.5.13.4 GR2: "The specific positioning
      *> is, however, determined by the implementor"), so no program here reads a position or a byte of the storage.
      *> What the standard does fix is observed: §1985:VI.5.13.4 GR1 (cite.py OK): "no other data item occupies any of
      *> the character positions between the leftmost and rightmost natural boundaries delimiting this data item", so
      *> a value stored in each synchronized item leaves its neighbours GA, GB, GC and GD as they were (leg 1), and
      *> each synchronized item keeps the value stored in it (leg 1). GR8 leaves the format of records holding
      *> synchronized items on the external media to the implementor, who must specify it, and a record written and
      *> read back through one description gives the values written (leg 2).
      *>   SYNC-ITEMS-INTACT
      *>   SYNC-RECORD-ROUNDTRIP
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6842E.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "PB6842E.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  SF.
       01  SREC.
           05  SA            PIC X.
           05  SN            PIC 9(4) COMP SYNC.
           05  SC            PIC X.
       WORKING-STORAGE SECTION.
       01  G.
           05  GA            PIC X VALUE "A".
           05  GN            PIC S9(4) COMP SYNCHRONIZED.
           05  GB            PIC X VALUE "B".
           05  FL            PIC 9(4) COMP SYNCHRONIZED LEFT.
           05  GC            PIC X VALUE "C".
           05  FR            PIC 9(4) COMP SYNC RIGHT.
           05  GD            PIC X VALUE "D".
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 1234 TO GN
           MOVE 5678 TO FL
           MOVE 4321 TO FR
           IF GA = "A" AND GB = "B" AND GC = "C" AND GD = "D"
              AND GN = 1234 AND FL = 5678 AND FR = 4321
              DISPLAY "SYNC-ITEMS-INTACT"
           ELSE
              DISPLAY "SYNC-ITEMS-DAMAGED"
           END-IF
           OPEN OUTPUT SF
           MOVE "X" TO SA
           MOVE 4242 TO SN
           MOVE "Y" TO SC
           WRITE SREC
           CLOSE SF
           OPEN INPUT SF
           READ SF AT END MOVE SPACE TO SA END-READ
           IF SA = "X" AND SN = 4242 AND SC = "Y"
              DISPLAY "SYNC-RECORD-ROUNDTRIP"
           ELSE
              DISPLAY "SYNC-RECORD-DAMAGED"
           END-IF
           CLOSE SF
           EXIT PROGRAM.
       END PROGRAM PB6842E.
      *>--- test
      *> id: g85_bf12_02
      *> rules: [1985-GR-VI.5.13.4-10]
      *> accept: [85]
      *>---
      *> §1985:VI.5.13.4 GR10 - "Any rules for synchronization of the
      *> records of a data file, as this affects the synchronization of
      *> elementary items, will be specified by the implementor."
      *> The rule's observable is the implementor's stated rule, and
      *> this case holds the implementation to it. WiseOwl COBOL's rule
      *> (docs/conformance/7/DOC-A.1-196, with DOC-A.1-195 and
      *> DOC-A.1-205): a record is never aligned or padded as a whole
      *> and a SYNCHRONIZED elementary item in it sits at the offset it
      *> would have without the clause, so each record written is byte
      *> for byte the record's own image: X + S9(4) COMP SYNC + X is
      *> 1 + 2 + 1 = 4 character positions, and two records make a file
      *> of exactly 8 positions.
      *> FS, FP and FX name the SAME file. Two records are written
      *> through FS, whose middle item carries SYNC.
      *>  XREAD: record 1 read back through FP, the same layout WITHOUT
      *>   SYNC; the three fields decode to the values written only if
      *>   no byte was inserted or moved for the SYNC description.
      *>  RAW: record 1 read through FX, one PIC X(4) record; "a" is its
      *>   first and "z" its fourth character position.
      *>  RAW2: record 2 read through FX. Where record 2 begins is what
      *>   GR10 observes: slack after record 1 (a record aligned or
      *>   padded as a whole) moves "b" off position 1 and "y" off
      *>   position 4 of the second X(4) record.
      *>  END: a third READ of FX takes AT END; slack after the last
      *>   record would be read as a further record.
      *> §1985:VI.5.13.4 GR5 keeps the item's own size for every use, so
      *> MOVE -1234 and the comparison are the same with or without
      *> SYNC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF1202.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FS ASSIGN TO "g85bf1202.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT FP ASSIGN TO "g85bf1202.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT FX ASSIGN TO "g85bf1202.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  FS.
       01  RS.
           05  RS-A  PIC X.
           05  RS-N  PIC S9(4) COMP SYNC.
           05  RS-Z  PIC X.
       FD  FP.
       01  RP.
           05  RP-A  PIC X.
           05  RP-N  PIC S9(4) COMP.
           05  RP-Z  PIC X.
       FD  FX.
       01  RX  PIC X(4).
       WORKING-STORAGE SECTION.
       01  FLG  PIC X(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT FS.
           MOVE "a" TO RS-A.
           MOVE -1234 TO RS-N.
           MOVE "z" TO RS-Z.
           WRITE RS.
           MOVE "b" TO RS-A.
           MOVE 1 TO RS-N.
           MOVE "y" TO RS-Z.
           WRITE RS.
           CLOSE FS.
           MOVE "NO" TO FLG.
           OPEN INPUT FP.
           READ FP
               AT END MOVE "EOF" TO FLG
               NOT AT END
                   IF RP-A = "a" AND RP-N = -1234 AND RP-Z = "z"
                       MOVE "YES" TO FLG
                   END-IF
           END-READ.
           CLOSE FP.
           DISPLAY "XREAD=" FLG.
           MOVE "NO" TO FLG.
           OPEN INPUT FX.
           READ FX
               AT END MOVE "EOF" TO FLG
               NOT AT END
                   IF RX(1:1) = "a" AND RX(4:1) = "z"
                       MOVE "YES" TO FLG
                   END-IF
           END-READ.
           DISPLAY "RAW=" FLG.
           MOVE "NO" TO FLG.
           READ FX
               AT END MOVE "EOF" TO FLG
               NOT AT END
                   IF RX(1:1) = "b" AND RX(4:1) = "y"
                       MOVE "YES" TO FLG
                   END-IF
           END-READ.
           DISPLAY "RAW2=" FLG.
           MOVE "NO" TO FLG.
           READ FX
               AT END MOVE "YES" TO FLG
           END-READ.
           DISPLAY "END=" FLG.
           CLOSE FX.
           EXIT PROGRAM.
       END PROGRAM G85BF1202.
      *>--- test
      *> id: g85_bf11_07
      *> rules: [1985-GR-VI.5.13.4-5]
      *> accept: [85]
      *>---
      *> §1985:VI.5.13.4 GR5 - "Whenever a SYNCHRONIZED item is referenced
      *> in the source program, the original size of the item, as shown
      *> in the PICTURE clause, the USAGE clause, and the SIGN clause, is
      *> used in determining any action that depends on size, such as
      *> justification, truncation, or overflow." Each SYNC item follows
      *> a one-character item, so alignment slack may exist around it;
      *> none of it may enter a size-dependent action.
      *>   justification: SJ PIC X(4) JUSTIFIED RIGHT SYNC, MOVE "AB"
      *>     = [  AB] (4 positions, VI.5.6.4 GR1).
      *>   truncation: SX PIC X(3) SYNC, MOVE "ABCDE" = [ABC]; SB PIC
      *>     9(3) SYNC, MOVE 12345 = 345 (high-order truncation
      *>     at the PICTURE's 3 digits, VI.6.19.4 GR4b); SS PIC S9(3)
      *>     SIGN LEADING SEPARATE SYNC RIGHT, MOVE -12345 = [-345].
      *>   overflow: SB = 999, ADD 1 ON SIZE ERROR: the result 1000
      *>     exceeds 3 digits, so the size error branch runs and SB
      *>     keeps 999 (VI.6.4.2 GR3), printing "OVF" and
      *>     then "SB=999".
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. G85BF1107.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01  R1.
000600     05  P1    PIC X.
000700     05  SJ    PIC X(4) JUSTIFIED RIGHT SYNCHRONIZED.
000800     05  P2    PIC X.
000900     05  SX    PIC X(3) SYNC.
001000     05  P3    PIC X.
001100     05  SB    PIC 9(3) SYNC.
001200     05  P4    PIC X.
001300     05  SS    PIC S9(3) SIGN IS LEADING SEPARATE SYNC RIGHT.
001400 01  D3        PIC 9(3).
       01  D3-E PIC ZZ9.
       01  SS-E PIC +999.
001500 PROCEDURE DIVISION.
001600 MAIN-PARA.
001700     MOVE "AB" TO SJ.
001800     MOVE "ABCDE" TO SX.
001900     MOVE 12345 TO SB.
002000     MOVE -12345 TO SS.
002100     MOVE SB TO D3.
           MOVE D3 TO D3-E
002200     DISPLAY "SJ=[" SJ "] SX=[" SX "] SB=" D3-E.
           MOVE SS TO SS-E
002300     DISPLAY "SS=[" SS-E "]".
002400     MOVE 999 TO SB.
002500     ADD 1 TO SB ON SIZE ERROR
           DISPLAY "OVF".
002600     MOVE SB TO D3.
           MOVE D3 TO D3-E
002700     DISPLAY "SB=" D3-E.
002800     EXIT PROGRAM.
       END PROGRAM G85BF1107.
      *>--- test
      *> id: g85_bf12_01
      *> rules: [1985-GR-VI.5.13.4-6]
      *> accept: [85]
      *>---
      *> §1985:VI.5.13.4 GR6 - with any form of the SYNCHRONIZED clause
      *> the operational sign appears in the sign position the SIGN
      *> clause specifies, explicitly (on the item) or implicitly (by
      *> inheritance from its group, §1985:VI.5.12.4 GR1).
      *> The rule: "the sign of the item appears in the sign position
      *> explicitly or implicitly specified by the SIGN clause."
      *> DERIVED, from the 1985 text alone:
      *>  §1985:VI.5.12.4 GR6a: with SEPARATE CHARACTER the sign is the
      *>  leading (trailing) character position, "this character
      *>  position is not a digit position"; GR6b: the S "is counted in
      *>  determining the size of the item", so S9(4) SEPARATE is 5
      *>  positions; GR6c: the signs are "+" and "-".
      *>  Each image is read by reference modification of the item
      *>  itself: §1985:IV.4.3.8.4.4 GR2 treats a numeric item "as if it
      *>  were redefined as an alphanumeric data item of the same size"
      *>  and GR1 gives "the sign position ... an ordinal number within
      *>  that data item". So no implementor alignment choice
      *>  (§1985:VI.5.13.4 GR2) enters any line.
      *>  EXPL: -42 LEADING SYNC [-0042]; -42 TRAILING SYNCHRONIZED
      *>        [0042-]; +42 LEADING SYNC LEFT [+0042]; +42 TRAILING
      *>        SYNC RIGHT [0042+].
      *>  CTRL: the LEADING SYNC image equals the same item without
      *>        SYNC.
      *>  IMPL: I1V has no SIGN clause of its own; its group says
      *>        TRAILING SEPARATE (GR1), so -42 is [0042-].
      *>  IMPLEQ: the same without SYNC agrees.
      *>  EMBED: TRAILING without SEPARATE (GR5a fixes the position,
      *>        GR5c leaves the sign's form to the implementor), so only
      *>        equality with the item without SYNC is pinned.
      *> Each leg fails if SYNC moves or drops the sign or changes the
      *> size the SIGN clause gives the item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF1201.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  P1.
           05  P1A  PIC X VALUE "p".
           05  P1V  PIC S9(4) SIGN IS LEADING SEPARATE CHARACTER
                    SYNC VALUE -42.
       01  P2.
           05  P2A  PIC X VALUE "p".
           05  P2V  PIC S9(4) SIGN IS TRAILING SEPARATE
                    SYNCHRONIZED VALUE -42.
       01  P3.
           05  P3A  PIC X VALUE "p".
           05  P3V  PIC S9(4) SIGN IS LEADING SEPARATE
                    SYNC LEFT VALUE +42.
       01  P4.
           05  P4A  PIC X VALUE "p".
           05  P4V  PIC S9(4) SIGN IS TRAILING SEPARATE
                    SYNC RIGHT VALUE +42.
       01  P5.
           05  P5A  PIC X VALUE "p".
           05  P5V  PIC S9(4) SIGN IS LEADING SEPARATE VALUE -42.
       01  I1 SIGN IS TRAILING SEPARATE.
           05  I1A  PIC X VALUE "p".
           05  I1V  PIC S9(4) SYNC VALUE -42.
       01  I2 SIGN IS TRAILING SEPARATE.
           05  I2A  PIC X VALUE "p".
           05  I2V  PIC S9(4) VALUE -42.
       01  J1.
           05  J1A  PIC X VALUE "p".
           05  J1V  PIC S9(4) SIGN IS TRAILING SYNC VALUE -42.
       01  J2.
           05  J2A  PIC X VALUE "p".
           05  J2V  PIC S9(4) SIGN IS TRAILING VALUE -42.
       01  FLG  PIC X(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "EXPL=[" P1V(1:5) "][" P2V(1:5) "][" P3V(1:5)
               "][" P4V(1:5) "]".
           MOVE "NO" TO FLG.
           IF P1V(1:5) = P5V(1:5)
               MOVE "YES" TO FLG
           END-IF.
           DISPLAY "CTRL=" FLG.
           DISPLAY "IMPL=[" I1V(1:5) "]".
           MOVE "NO" TO FLG.
           IF I1V(1:5) = I2V(1:5)
               MOVE "YES" TO FLG
           END-IF.
           DISPLAY "IMPLEQ=" FLG.
           MOVE "NO" TO FLG.
           IF J1V(1:4) = J2V(1:4)
               MOVE "YES" TO FLG
           END-IF.
           DISPLAY "EMBED=" FLG.
           EXIT PROGRAM.
       END PROGRAM G85BF1201.
      *>--- test
      *> id: g85_bf04_02
      *> rules: [1985-GR-VI.5.13.4-7, 1985-GR-VI.5.13.4-9]
      *> accept: [85]
      *>---
      *> §1985:VI.5.13.4 GR7 - SYNC in and under an OCCURS entry
      *> §1985:VI.5.13.4 GR9 - no automatic alignment of DISPLAY items
      * GR7: T1 carries SYNC on an item subordinate to the OCCURS entry,
      * T3 in the entry with the OCCURS clause. "Each occurrence of the
      * data item is SYNCHRONIZED" (GR7a): every occurrence is its own
      * item and keeps its own value (T1(n), T3(n) lines; a layout that
      * overlapped occurrences or synchronized only the first breaks
      * them). GR7b generates any implicit FILLER "for each occurrence",
      * so every occurrence has one size and the table is 3 occurrences
      * of it: PEROCC=YES. The sizes themselves are the implementor's
      * (GR8b): WiseOwl COBOL documents no FILLER (DOC-A.1-195) and a
      * 2-byte S9(4) COMP (DOC-A.1-205/208): OCC=1+2=3, TAB=9,
      * T3LEN=1+6=7. GR9: automatic alignment may not touch "within a
      * record, data items whose usage is DISPLAY": D1 is exactly its
      * characters, D1LEN=6 and D1=A1234C, whatever the implementor
      * elects. For the binary item the option is the implementor's;
      * WiseOwl COBOL does not take it (DOC-A.1-195), so B1LEN=4 (an
      * elected alignment answers 5 or 6).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF0402.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      * T1: SYNCHRONIZED on an item subordinate to the OCCURS entry.
       01 T1.
           05 T1E OCCURS 3 TIMES.
               10 T1A PIC X.
               10 T1B PIC S9(4) COMP SYNC.
      * T3: SYNCHRONIZED in the entry that carries the OCCURS clause.
       01 T3.
           05 T3P PIC X VALUE "P".
           05 T3E PIC S9(4) COMP SYNC OCCURS 3 TIMES.
      * D1: a record of DISPLAY items only, no SYNCHRONIZED clause.
       01 D1.
           05 D1A PIC X VALUE "A".
           05 D1B PIC 9(4) VALUE 1234.
           05 D1C PIC X VALUE "C".
      * B1: a binary item in a record, no SYNCHRONIZED clause.
       01 B1.
           05 B1A PIC X.
           05 B1B PIC S9(4) COMP.
           05 B1C PIC X.
       01 IX PIC 9.
       01 W-NUM PIC S9(4) SIGN LEADING SEPARATE.
       01 W-LEN PIC 9(4).
       01 W-OCC PIC 9(4).
       01  IX-E PIC X.
       01  W-NUM-E PIC +9999.
       01  W-OCC-E PIC ZZZ9.
       01  W-LEN-E PIC ZZZ9.
       PROCEDURE DIVISION.
       P1.
           PERFORM VARYING IX FROM 1 BY 1 UNTIL IX > 3
               MOVE IX TO T1A (IX)
               COMPUTE T1B (IX) = IX * 1000 + 7
               COMPUTE T3E (IX) = IX * -11
           END-PERFORM.
           PERFORM VARYING IX FROM 1 BY 1 UNTIL IX > 3
               MOVE T1B (IX) TO W-NUM
               MOVE IX TO IX-E
               MOVE W-NUM TO W-NUM-E
               DISPLAY "T1(" IX-E ")=" T1A (IX) " " W-NUM-E
           END-PERFORM.
           PERFORM VARYING IX FROM 1 BY 1 UNTIL IX > 3
               MOVE T3E (IX) TO W-NUM
               MOVE IX TO IX-E
               MOVE W-NUM TO W-NUM-E
               DISPLAY "T3(" IX-E ")=" W-NUM-E
           END-PERFORM.
           DISPLAY "T3P=" T3P.
           COMPUTE W-OCC = FUNCTION LENGTH (T1E (2)).
           COMPUTE W-LEN = FUNCTION LENGTH (T1).
           MOVE W-OCC TO W-OCC-E
           MOVE W-LEN TO W-LEN-E
           DISPLAY "OCC=" W-OCC-E " TAB=" W-LEN-E.
           IF W-LEN = 3 * W-OCC
               DISPLAY "PEROCC=YES"
           ELSE
               DISPLAY "PEROCC=NO"
           END-IF.
           COMPUTE W-LEN = FUNCTION LENGTH (T3).
           MOVE W-LEN TO W-LEN-E
           DISPLAY "T3LEN=" W-LEN-E.
           COMPUTE W-LEN = FUNCTION LENGTH (D1).
           MOVE W-LEN TO W-LEN-E
           DISPLAY "D1LEN=" W-LEN-E.
           DISPLAY "D1=" D1.
           COMPUTE W-LEN = FUNCTION LENGTH (B1).
           MOVE W-LEN TO W-LEN-E
           DISPLAY "B1LEN=" W-LEN-E.
           EXIT PROGRAM.
       END PROGRAM G85BF0402.
      *>--- test
      *> id: 1985-SR-VI_5_13_3-1
      *> rules: [1985-SR-VI.5.13.3-1]
      *> portable: unverified
      *>---
      *> §1985:VI.5.13.3 SR1 (THE SYNCHRONIZED CLAUSE). A refusal: the
      *> rule forbids line 6 of the program below, and WiseOwl refuses
      *> it at 85 with COBOL0900 there; a compiler that accepts it
      *> fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. SYNCTEST.
000300 ENVIRONMENT DIVISION.
000400 DATA DIVISION.
000500 WORKING-STORAGE SECTION.
000600 01  GRP SYNCHRONIZED.
000700     05  FLD PIC 9(4) VALUE 1234.
000800 PROCEDURE DIVISION.
000900 MAIN-PARA.
001000     DISPLAY FLD.
001100     STOP RUN.
