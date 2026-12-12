*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb240-call-bit-redefines-unaligned
*> rules: [SR-14.9.4.3-6]
*> portable: unverified
*>---
      *> kb/Work PB240 - ISO 14.9.4.3 SR6: a BY REFERENCE bit item "shall be
      *> described such that it is aligned on a byte boundary". RB2 is
      *> reached through a REDEFINES view: R starts at the first bit of X
      *> (13.18.44.4 GR1) and RB2 follows the same-level 3-bit RB1, sharing
      *> its byte (8.5.1.6.3 rule 1), so RB2 starts at bit 3. Before PB240
      *> the screen could not walk a REDEFINES view and ACCEPTED it unproven
      *> (COBOL1683 now).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB240NB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 X PIC X(4).
          05 R REDEFINES X.
             10 RB1 PIC 1(3) USAGE BIT.
             10 RB2 PIC 1(8) USAGE BIT.
       PROCEDURE DIVISION.
       MAIN.
           CALL "PB240NBS" USING BY REFERENCE RB2
           STOP RUN.
*>--- test
*> id: pb5640-call-bit-refmod-data-length-2023
*> rules: [SR-14.9.4.3-6]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB5640. §2023:14.9.4.3 SR6: a bit identifier-2 passed BY REFERENCE "shall be described such that it is aligned on a byte
      *> boundary and that subscripting and the leftmost position in a reference modification of identifier-2 consist of only fixed-point
      *> numeric literals or arithmetic expressions whose result is a positive integer" — the LENGTH is not constrained at 2023, so B8(1:L)
      *> with the data-name L is accepted and the called program receives the first eight bits, 11111111 (2002 and 2014 require the length to
      *> be a literal too: pb5640-call-bit-refmod-data-length). Why it can fail: the whole-reference-modification rule of 2002 and 2014 is
      *> applied at 2023 and the program is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5640F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 L PIC 9(2) VALUE 8.
       01 BG.
          05 B8 PIC 1(16) USAGE BIT VALUE B"1111111100000000".
       PROCEDURE DIVISION.
       MAIN.
           CALL "PB5640T" USING BY REFERENCE B8(1:L)
           GOBACK.
       END PROGRAM PB5640F.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5640T.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LB PIC 1(8) USAGE BIT.
       PROCEDURE DIVISION USING LB.
       MAIN.
           DISPLAY LB.
           GOBACK.
       END PROGRAM PB5640T.
*>--- test
*> id: pb240_call_operand_screens
*> rules: [SR-14.9.4.3-6, SR-14.9.4.3-11]
*> accept: [2014]
*> portable: unverified
*>---
      *> kb/Work PB240 - the two 14.9.4.3 operand screens, on their LEGAL
      *> side. Each CALL below is conforming source.
      *>
      *> 1. SR6 through a REDEFINES view: VB2 starts at bit 8 of W - the
      *>    redefinition "starts at the first bit of the data item referenced
      *>    by data-name-2" (13.18.44.4 GR1) and VB1's 8 bits fill the first byte
      *>    (8.5.1.6.3) - so it IS "aligned on a byte boundary" and crosses
      *>    BY REFERENCE; the callee's MOVE lands in W's second byte through
      *>    14.2.3 GR8 ("the same storage area"): VB2=10101010 before,
      *>    01010101 after, and VB1 untouched: 11110000.
      *> 2. ANY LENGTH at a Format-2 CALL. SR11 bans it in FORMAT 1 and
      *>    SR18 bans identifier-4 (BY CONTENT / BY VALUE) in Format 2; a
      *>    Format-2 BY REFERENCE identifier-2 is instead subject to
      *>    14.8.2.3.2, whose rule d) makes an ANY LENGTH formal match any
      *>    length ("its length is considered to match the length of the
      *>    corresponding argument") and rule e) lets an ANY LENGTH argument
      *>    meet an ANY LENGTH formal. PB240IN receives X (6 characters) as
      *>    its ANY LENGTH L (13.18.2.4 GR1b - six repetitions): L=ABCDEF;
      *>    forwards L BY REFERENCE AS NESTED to PB240LF's ANY LENGTH M:
      *>    M=ABCDEF; whose MOVE ALL "Z" fills the six positions of X's
      *>    storage: X=ZZZZZZ.
      *> Accepted from 2014 (kb/Work PB5611): COBOL-2002 refuses leg 2 under
      *> its one ANY LENGTH rule for every format of CALL, "Identifier-2,
      *> identifier-3, and identifier-4 shall not be described with the ANY
      *> LENGTH clause" (§2002:14.8.4.2 SR10); 2014 split it into SR11 and
      *> SR18 (§2014:14.9.4.2 SR11), the 2023 rules above.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB240MN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(6) VALUE "ABCDEF".
       01 W PIC X(2).
       01 V REDEFINES W.
          05 VB1 PIC 1(8) USAGE BIT.
          05 VB2 PIC 1(8) USAGE BIT.
       PROCEDURE DIVISION.
       MAIN.
           MOVE B"11110000" TO VB1
           MOVE B"10101010" TO VB2
           DISPLAY "VB2=" VB2
           CALL "PB240BT" AS NESTED USING BY REFERENCE VB2
           DISPLAY "VB2=" VB2
           DISPLAY "VB1=" VB1
           CALL "PB240IN" AS NESTED USING BY REFERENCE X
           DISPLAY "X=" X
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB240BT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 FB PIC 1(8) USAGE BIT.
       PROCEDURE DIVISION USING BY REFERENCE FB.
       MAIN.
           MOVE B"01010101" TO FB
           GOBACK.
       END PROGRAM PB240BT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB240IN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X ANY LENGTH.
       PROCEDURE DIVISION USING BY REFERENCE L.
       MAIN.
           DISPLAY "L=" L
           CALL "PB240LF" AS NESTED USING BY REFERENCE L
           GOBACK.
       END PROGRAM PB240IN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB240LF COMMON.
       DATA DIVISION.
       LINKAGE SECTION.
       01 M PIC X ANY LENGTH.
       PROCEDURE DIVISION USING BY REFERENCE M.
       MAIN.
           DISPLAY "M=" M
           MOVE ALL "Z" TO M
           GOBACK.
       END PROGRAM PB240LF.
       END PROGRAM PB240MN.
*>--- test
*> id: pb132-call-returning-screen-name
*> rules: [SR-14.9.4.3-7]
*> portable: unverified
*>---
      *> ISO 14.9.4.3 SR7: identifier-3 shall reference a data item defined in the file, working-storage,
      *> local-storage, or linkage section. A SCREEN SECTION entry is none of these - and the old resolve
      *> failure staged the answer to RUN time, the PB88 wrong-stage shape (kb/Work PB132; R32 posture:
      *> "declared in an unsupported section" is not "undefined").
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB132N10.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9(4).
       SCREEN SECTION.
       01 SCR-A.
          02 LINE 1 COLUMN 1 VALUE "HI".
       PROCEDURE DIVISION.
       MAIN.
           CALL "SUB" RETURNING SCR-A
           STOP RUN.
*>--- test
*> id: pb132-call-returning-bit-unaligned
*> rules: [SR-14.9.4.3-8]
*> portable: unverified
*>---
      *> ISO 14.9.4.3 SR8: a CALL RETURNING bit item shall be aligned on a byte boundary - the SAME
      *> chokepoint as SR6's argument screen, exercised through its isReturning arm (kb/Work PB132).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB132N12.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          02 A PIC 1(3) USAGE BIT.
          02 B PIC 1(5) USAGE BIT.
       PROCEDURE DIVISION.
       MAIN.
           CALL "SUB" RETURNING B
           STOP RUN.
*>--- test
*> id: l1-call-returning-constant-record
*> rules: [SR-14.9.4.3-9]
*> portable: unverified
*>---
      *> ISO §2023:14.9.4.3 SR9 — "Identifier-3 is a receiving operand."
      *> (cite.py --check 14.9.4.3 "Identifier-3 is a receiving operand." -> OK, §2023:14.9.4.3 Syntax rules 9.)
      *>
      *> DERIVED BEFORE MEASURING. SR9 classifies the CALL … RETURNING operand, and the classification is
      *> not decorative: every "shall not be specified as a receiving operand" rule in the standard then
      *> applies to it. §2023:13.18.15.3 SR2 is one of them — no part of a CONSTANT RECORD may be a receiving
      *> operand — so `CALL "SUB" RETURNING <item of a CONSTANT RECORD>` shall be REJECTED, at every
      *> edition where CALL … RETURNING exists (2002+).
      *>
      *> WHY THIS FIXTURE AND NOT THE BY REFERENCE ONE. `conformance:negative/pb128-call-constant-by-
      *> reference` pins the SAME §2023:13.18.15.3 SR2 screen in the identifier-2 slot (§2023:14.9.4.3 SR5), and the two slots
      *> are separate arms of one dispatch: identifier-2 rode ExpressionBinder.ResolveReceiving while
      *> identifier-3 was resolved with the plain sending resolver, so the RETURNING position bound a
      *> writable carrier over a structured constant and the callee's returned value overwrote it with no
      *> diagnostic. Fixing one arm of a two-arm dispatch and testing only that arm is this repository's
      *> most reproducible defect shape; this fixture is the second arm's witness.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1CRETK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K CONSTANT RECORD.
          05 KA PIC 9(4) VALUE 1234.
       PROCEDURE DIVISION.
       MAIN.
           CALL "SUB" RETURNING KA
           STOP RUN.
*>--- test
*> id: goback_returning
*> rules: [SR-14.9.4.3-9, GR-14.9.4.4-4, GR-14.9.18.4-2]
*> accept: [2002]
*> portable: unverified
*>---
      *> GOBACK RETURNING - an IMPLEMENTOR EXTENSION, gated at the GOBACK statement's own COBOL-2002
      *> introduction (kb/Work PB407). ISO 14.9.18.2's general format has exactly two alternatives inside its
      *> choice-indicator bracket, raising-phrase and status-phrase; there is NO RETURNING or GIVING phrase,
      *> and 14.9.18.4 GR2's RETURNING is the PROCEDURE DIVISION HEADER's item - "If a RETURNING phrase is
      *> specified in the procedure division header of the program containing the GOBACK statement, the value
      *> in the data item referenced by that RETURNING phrase becomes the result of the program activation."
      *> The extension means exactly that: move the operand into the header RETURNING item, then return. This
      *> golden pins the ACCEPTED extension's behaviour; it is not evidence that the standard prints it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GBRETMAIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(4) VALUE 40.
       01 B PIC 9(4) VALUE 2.
       01 R PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           CALL "GBRETSUB" USING A B RETURNING R.
           DISPLAY "SUM=" R.
           MOVE 7 TO A.
           MOVE 6 TO B.
           CALL "GBRETSUB" USING A B RETURNING R.
           DISPLAY "SUM2=" R.
           GOBACK.
       END PROGRAM GBRETMAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GBRETSUB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-SUM PIC 9(4).
       LINKAGE SECTION.
       01 LK-A PIC 9(4).
       01 LK-B PIC 9(4).
       01 LK-R PIC 9(4).
       PROCEDURE DIVISION USING LK-A LK-B RETURNING LK-R.
       P.
           COMPUTE WS-SUM = LK-A + LK-B.
           GOBACK RETURNING WS-SUM.
       END PROGRAM GBRETSUB.
