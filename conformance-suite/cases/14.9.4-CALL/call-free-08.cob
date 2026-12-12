*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb128-call-constant-by-reference
*> rules: [SR-14.9.4.3-5]
*> portable: unverified
*>---
      *> ISO 13.18.15.3 SR2: no part of a CONSTANT RECORD may be a receiving operand. CALL BY REFERENCE
      *> arguments bypassed the receiving chokepoint via a direct resolve, so the callee could silently
      *> overwrite a structured constant (kb/Work PB128; batch 8's SR-14.9.4.3-5 find).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB128NG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K CONSTANT RECORD.
          05 KA PIC X(4) VALUE "AAAA".
       PROCEDURE DIVISION.
       MAIN.
           CALL "SUB" USING BY REFERENCE KA
           STOP RUN.
*>--- test
*> id: pb258_call_address_identifier_sending
*> rules: [SR-14.9.4.3-5]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB258 - inventory row SR-14.9.4.3-5, the exception arm.
      *> ISO 14.9.4.3 SR5: "If the BY REFERENCE phrase is specified or
      *> implied for an identifier-2 and identifier-2 is not an
      *> address-identifier, it is a receiving operand." SR4: "... or if
      *> identifier-2 is an address-identifier, identifier-2 is a sending
      *> operand." The exception is load-bearing: 8.4.3.11.3 SR5 and
      *> 8.4.3.13.3 SR4 say of each address-identifier "This identifier
      *> format shall not be specified as a receiving operand", and Annex
      *> D.6.5.6.4: "it will never be updated even when passed by
      *> reference. It behaves like being passed by content."
      *>
      *> THE DISCRIMINATING CASE: in ONE statement, an address-identifier
      *> and an ordinary identifier-2, both BY REFERENCE (specified, then
      *> implied). Each callee stores into BOTH formals. The ordinary
      *> identifier-2 is receiving (14.2.3 GR8: the formal "occupies the
      *> same storage area as the argument"), so its store reaches the
      *> caller; the address-identifier is sending, so its store does not.
      *> In Format 2 the ordinary identifier-2 is itself a POINTER (SR10,
      *> the class-pointer ban, is a FORMAT 1 rule), so the two arguments
      *> share their class and differ ONLY in being an address-identifier.
      *>
      *> EXPECTED VALUES, DERIVED FROM THE RULES:
      *>  1. Format 1, BY REFERENCE ADDRESS OF R N. 8.4.3.11.4 GR1: the
      *>     pointer "contains the address of identifier-1", so LR=HEL and
      *>     the MOVE through it lands in R: R=XYZLO. The callee's ADD 5
      *>     reaches N (receiving): N=0015.
      *>  2. Format 1 again, bare: 14.9.4.4 GR5 assumes BY REFERENCE. The
      *>     first call's SET LA TO NULL did not reach anything (sending),
      *>     so the address is live: LR=XYZ; N receives again: N=0020.
      *>  3. Format 2 data arm, BY REFERENCE ADDRESS OF R, BY REFERENCE P
      *>     with P set to ADDRESS OF R: PA>XYZLO, PP>XYZLO. The callee
      *>     nulls both formals; P received the store: P=NULL.
      *>  4. Format 2 bare (14.9.4.4 GR9 a)1: an argument meeting SR3 is
      *>     BY REFERENCE), P NOT reset: PA>XYZLO (the address-identifier
      *>     is fresh) while PP=NULL (the store of call 3 persisted).
      *>  5. Format 2 program arm, the same shape over PROGRAM-POINTERs:
      *>     the address of PB258TG and Q set to it. Call 5: both
      *>     activate it (TARGET CALLED twice), the callee nulls both
      *>     formals, Q=NULL. Call 6, bare, Q not reset: the
      *>     address-identifier activates PB258TG (TARGET CALLED) and
      *>     QP=NULL.
      *> Below 2002 every address-identifier operand is refused by the
      *> edition gate: conformance:cases/14.9.4-CALL/pb239-call-address-identifier-at-85.
      *> 12.3.8.4 GR10 a)/b): each Format-2 callee is given a program
      *> prototype definition ahead of every other unit (10.6.2 SR1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB258PR IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 PA USAGE POINTER.
       01 PP USAGE POINTER.
       PROCEDURE DIVISION USING BY REFERENCE PA PP.
       END PROGRAM PB258PR.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB258PQ IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 QA USAGE PROGRAM-POINTER.
       01 QP USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION USING BY REFERENCE QA QP.
       END PROGRAM PB258PQ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB258MN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM PB258PR
           PROGRAM PB258PQ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC X(5) VALUE "HELLO".
       01 N PIC 9(4) VALUE 10.
       01 P USAGE POINTER.
       01 Q USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
       MAIN.
           CALL "PB258F1" USING BY REFERENCE ADDRESS OF R N
           DISPLAY "R=" R " N=" N
           CALL "PB258F1" USING ADDRESS OF R N
           DISPLAY "R=" R " N=" N
           SET P TO ADDRESS OF R
           CALL PB258PR USING BY REFERENCE ADDRESS OF R
                              BY REFERENCE P
           IF P = NULL DISPLAY "P=NULL" ELSE DISPLAY "P=SET" END-IF
           CALL PB258PR USING ADDRESS OF R P
           SET Q TO ADDRESS OF PROGRAM "PB258TG"
           CALL PB258PQ USING BY REFERENCE
                              ADDRESS OF PROGRAM "PB258TG"
                              BY REFERENCE Q
           IF Q = NULL DISPLAY "Q=NULL" ELSE DISPLAY "Q=SET" END-IF
           CALL PB258PQ USING ADDRESS OF PROGRAM "PB258TG" Q
           GOBACK.
       END PROGRAM PB258MN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB258F1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LA USAGE POINTER.
       01 LN PIC 9(4).
       01 LR PIC X(3) BASED.
       PROCEDURE DIVISION USING LA LN.
       MAIN.
           IF LA = NULL
               DISPLAY "LA=NULL"
           ELSE
               SET ADDRESS OF LR TO LA
               DISPLAY "LR=" LR
               MOVE "XYZ" TO LR
           END-IF
           SET LA TO NULL
           ADD 5 TO LN
           GOBACK.
       END PROGRAM PB258F1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB258PR.
       DATA DIVISION.
       LINKAGE SECTION.
       01 PA USAGE POINTER.
       01 PP USAGE POINTER.
       01 LR PIC X(5) BASED.
       PROCEDURE DIVISION USING BY REFERENCE PA PP.
       MAIN.
           IF PA = NULL
               DISPLAY "PA=NULL"
           ELSE
               SET ADDRESS OF LR TO PA
               DISPLAY "PA>" LR
           END-IF
           IF PP = NULL
               DISPLAY "PP=NULL"
           ELSE
               SET ADDRESS OF LR TO PP
               DISPLAY "PP>" LR
           END-IF
           SET PA TO NULL
           SET PP TO NULL
           GOBACK.
       END PROGRAM PB258PR.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB258PQ.
       DATA DIVISION.
       LINKAGE SECTION.
       01 QA USAGE PROGRAM-POINTER.
       01 QP USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION USING BY REFERENCE QA QP.
       MAIN.
           IF QA = NULL
               DISPLAY "QA=NULL"
           ELSE
               CALL QA
           END-IF
           IF QP = NULL
               DISPLAY "QP=NULL"
           ELSE
               CALL QP
           END-IF
           SET QA TO NULL
           SET QP TO NULL
           GOBACK.
       END PROGRAM PB258PQ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB258TG.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "TARGET CALLED"
           GOBACK.
       END PROGRAM PB258TG.
*>--- test
*> id: call_by_reference_wide_comp5
*> rules: [SR-14.9.4.3-5, GR-14.9.4.4-5]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work R12 - a native fixed-point leaf crosses the CALL boundary in a cell of its OWN carrier
      *> type, so a BinaryCapacity item's full container range survives BY REFERENCE aliasing.
      *> Derived from ISO/IEC 1989:2023:
      *>   14.2.3 GR8 - "the activated runtime element operates as if the formal parameter occupies the
      *>                same storage area as the argument": the callee's ADD is visible to the caller, and
      *>                a container-range value (CONFORMANCE.md DOC-A.1-208, the R10 ownership decision) must cross
      *>                whole. Before R12 the wide/unsigned tiers rode a half-implemented string crossing:
      *>                the generated C# did not compile for BY REFERENCE, and BY CONTENT truncated to the
      *>                picture-digit image.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R12MAIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W18 PIC 9(18) COMP-5.
       01 W19 PIC 9(19) COMP-5.
       01 BIG PIC 9(20).
       PROCEDURE DIVISION.
      *> The 8-byte unsigned container max (2^64-1) survives the round trip untouched.
           MOVE FUNCTION HIGHEST-ALGEBRAIC(W18) TO W18.
           CALL "R12ECHO" USING W18.
           MOVE W18 TO BIG.
           DISPLAY "W18-AFTER=" BIG.
      *> The 16-byte tier: the callee's ADD 1 reaches the caller's storage (GR8 aliasing).
           MOVE 5 TO W19.
           CALL "R12ADD1" USING W19.
           DISPLAY "W19-AFTER=" W19.
           GOBACK.
       END PROGRAM R12MAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R12ECHO.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L18 PIC 9(18) COMP-5.
       PROCEDURE DIVISION USING L18.
           GOBACK.
       END PROGRAM R12ECHO.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R12ADD1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L19 PIC 9(19) COMP-5.
       PROCEDURE DIVISION USING L19.
           ADD 1 TO L19.
           GOBACK.
       END PROGRAM R12ADD1.
*>--- test
*> id: pb132-call-bit-unaligned
*> rules: [SR-14.9.4.3-6]
*> portable: unverified
*>---
      *> ISO 14.9.4.3 SR6: a BY REFERENCE bit item shall be described such that it is aligned on a byte
      *> boundary. B follows a same-level 3-bit item (8.5.1.6.3 rule 1 - it SHARES the byte), so it starts
      *> at bit 3 (kb/Work PB132; the 8.5.1.6.3 cursor walk is the one law - BitLayout.StartBitWithin).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB132N6.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          02 A PIC 1(3) USAGE BIT.
          02 B PIC 1(5) USAGE BIT.
       PROCEDURE DIVISION.
       MAIN.
           CALL "SUB" USING B
           STOP RUN.
*>--- test
*> id: pb132-call-bit-variable-subscript
*> rules: [SR-14.9.4.3-6]
*> portable: unverified
*>---
      *> ISO 14.9.4.3 SR6 (second clause): a BY REFERENCE bit item's subscripts shall consist of only
      *> fixed-point numeric literals or all-literal arithmetic expressions without exponentiation - a
      *> variable subscript leaves the referenced address unprovable at compile time.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB132N7.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          02 BT PIC 1(8) USAGE BIT OCCURS 3.
       01 I PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       MAIN.
           CALL "SUB" USING BT(I)
           STOP RUN.
*>--- test
*> id: pb132_bit_byref_aligned
*> rules: [SR-14.9.4.3-6]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB132 - ISO 14.9.4.3 SR6's LEGAL side: a byte-aligned bit item (B8 starts the record;
      *> BT's 8-bit stride keeps every occurrence aligned, so the constant-subscripted BT(2) is provable
      *> at bit 8) passes BY REFERENCE, and 14.2.3 GR8 makes the callee's store visible to the caller.
      *> Derived: the callee moves B"01011110" through the reference formal into each argument.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB132BA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          02 B8 PIC 1(8) USAGE BIT.
       01 T.
          02 BT PIC 1(8) USAGE BIT OCCURS 3.
       PROCEDURE DIVISION.
       MAIN.
           MOVE B"10100001" TO B8
           MOVE B"11111111" TO BT(2)
           CALL "PB132BS" AS NESTED USING B8
           CALL "PB132BS" AS NESTED USING BT(2)
           DISPLAY "B8=" B8
           DISPLAY "BT2=" BT(2)
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB132BS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LB PIC 1(8) USAGE BIT.
       PROCEDURE DIVISION USING LB.
       P.
           MOVE B"01011110" TO LB
           GOBACK.
       END PROGRAM PB132BS.
       END PROGRAM PB132BA.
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
