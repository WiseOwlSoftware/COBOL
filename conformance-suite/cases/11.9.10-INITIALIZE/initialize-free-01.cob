*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1508-options-initialize-section-repeated
*> rules: [FMT-11.9.10.2]
*> portable: unverified
*>---
      *> ISO 11.9.10.2 encloses LOCAL-STORAGE, SCREEN and WORKING-STORAGE in choice indicators inside
      *> braces; 5.2.6.4: "any single alternative shall be specified only once". kb/Work PB1508: the
      *> repeated WORKING-STORAGE was folded by a bitwise OR and compiled clean.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1508NC.
       OPTIONS.
           INITIALIZE WORKING-STORAGE WORKING-STORAGE TO X"5A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
*>--- test
*> id: pb152_options_initialize_local_storage
*> rules: [GR-11.9.10.4-1, GR-11.9.10.4-2, GR-14.6.2.3.2-1]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB152 - the background is RE-LAID ON EVERY ACTIVATION for LOCAL-STORAGE.
      *>
      *> 13.6.4 GR1 makes local-storage automatic data: its storage is allocated afresh each time the runtime
      *> element is activated, and 14.6.2.3.2's actions are the initial state that allocation enters. So the
      *> 11.9.10.4 GR2 fill is not a one-time seed - a second CALL must see the background again, whatever the
      *> first activation left behind. This golden mutates the item between the two calls, so an implementation
      *> that laid the fill once at program load fails it.
      *>
      *> It also carries the 11.9.10.4 GR1 fold from the LOCAL-STORAGE side: the clause names ALL, and GR1 says
      *> "If ALL is specified, LOCAL-STORAGE, SCREEN, and WORKING-STORAGE apply" - so LS is selected without
      *> being named. (pb152_options_initialize_sections carries the other direction: a clause naming ONE
      *> section leaves the other at its baseline.)
      *>
      *> EXPECTED: both activations report ZZZZ (0x5A = 'Z', 11.9.10.4 GR5 c), and the mutation the first
      *> activation makes is invisible to the second.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB152LSMAIN.
       PROCEDURE DIVISION.
       MAIN.
           CALL "PB152LSSUB".
           CALL "PB152LSSUB".
           GOBACK.
       END PROGRAM PB152LSMAIN.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB152LSSUB.
       OPTIONS.
           INITIALIZE ALL TO X"5A".
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 L PIC X(4).
       PROCEDURE DIVISION.
       SUB-MAIN.
           DISPLAY "L=[" L "]".
           MOVE "muta" TO L.
           DISPLAY "AFTER=[" L "]".
       END PROGRAM PB152LSSUB.
*>--- test
*> id: pb152_options_initialize_background
*> rules: [GR-11.9.10.4-1, GR-11.9.10.4-4, GR-11.9.10.4-5, GR-14.6.2.3.2-1, GR-14.6.2.3.2-L2.1]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB152 - THE 14.6.2.3.2 ACTION-1 BACKGROUND over the DATA DIVISION, and its ORDER against
      *> action 2. Every expected value below is derived from the standard, never from an oracle.
      *>
      *> 14.6.2.3.2 numbers the initial-state actions and the first two settle both scope and sequence:
      *>   1) "If the INITIALIZE clause is specified in the OPTIONS paragraph, the storage allocated for the
      *>      implied or associated sections is set to the specified-fill-character."
      *>   2) "The internal data described in the working-storage section and local-storage section is
      *>      initialized as described in 13.18.63, VALUE clause."
      *> So the fill is a BACKGROUND laid down FIRST and then OVERWRITTEN by VALUE clauses - NOT a per-item
      *> substitute for a missing VALUE. B is the pin on that ordering: it fails if anyone implements the fill
      *> as "use the fill when there is no VALUE" while also failing to lay it under one that has a VALUE.
      *>
      *> THE FILL LITERAL IS X"5A", NOT "Z": 11.9.10.3 SR1 requires a "one-byte hexadecimal-alphanumeric
      *> literal", and 8.3.3.2.2 gives the alphanumeric literal exactly two formats - format 1 ("..." / '...')
      *> and format 2 (X"..."). "Hexadecimal-alphanumeric" names FORMAT 2. 0x5A is 'Z'.
      *>
      *> EXPECTED VALUES, per 11.9.10.4 GR5 c ("If literal-1 is specified, that literal is the
      *> specified-fill-character") over each item's own character positions:
      *>   A   PIC X(4)   - 4 alphanumeric positions            -> ZZZZ
      *>   NE  PIC ZZZ9   - numeric-edited, 4 positions          -> ZZZZ
      *>   NAT PIC N(3)   - national, 3 positions                -> ZZZ
      *>   BL  PIC 1(4)   - DISPLAY boolean, one character per position (13.18.60.3 SR13b implies DISPLAY;
      *>                    the D-B1 representation) -> ZZZZ
      *>   NUM PIC 9(4)   - action 1 names "the storage allocated", with NO numeric exception (owner decision
      *>                    kb/Work R53, which overturned the former "a native numeric carrier takes its zero"
      *>                    determination; 13.18.63.4 GR4 c)'s "undefined" is the NO-clause baseline of
      *>                    11.9.10.4 GR6). A USAGE DISPLAY item's storage is its 4 character positions -> ZZZZ
      *>   NB  PIC 9(4) COMP, NP PIC S9(3) COMP-3, NF COMP-1 - the BYTES of their storage take the fill byte
      *>                    X'5A'. Each sits alone in a group (NBG/NPG/NFG), whose first and last character
      *>                    positions are read with FUNCTION ORD (15.70.1: "The lowest ordinal position is
      *>                    1", so the byte X'5A' - the character U+005A - is 91) -> 91 91 for each
      *>   NG  a group of a DISPLAY and a COMP numeric leaf -> all four bytes X'5A' -> 91 91
      *>   NV  PIC 9(4) VALUE 7 - action 2 overwrites action 1 -> 0007
      *>   B   PIC X(4) VALUE "vv" - action 2 overwrites action 1; the VALUE stores left-justified with space
      *>                    fill to the item width -> "vv  "
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB152BG.
       OPTIONS.
           INITIALIZE ALL TO X"5A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A   PIC X(4).
       01 NE  PIC ZZZ9.
       01 NAT PIC N(3).
       01 BL  PIC 1(4).
       01 NUM PIC 9(4).
       01 NBG.
          05 NB PIC 9(4) COMP.
       01 NPG.
          05 NP PIC S9(3) COMP-3.
       01 NFG.
          05 NF COMP-1.
       01 NG.
          05 NGA PIC 9(2).
          05 NGB PIC 9(4) COMP.
       01 NV  PIC 9(4) VALUE 7.
       01 B   PIC X(4) VALUE "vv".
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "A=[" A "]".
           DISPLAY "NE=[" NE "]".
           DISPLAY "NAT=[" NAT "]".
           DISPLAY "BL=[" BL "]".
           DISPLAY "NUM=[" NUM "]".
           DISPLAY "NB=" FUNCTION ORD(NBG(1:1)) " "
               FUNCTION ORD(NBG(2:1)).
           DISPLAY "NP=" FUNCTION ORD(NPG(1:1)) " "
               FUNCTION ORD(NPG(2:1)).
           DISPLAY "NF=" FUNCTION ORD(NFG(1:1)) " "
               FUNCTION ORD(NFG(4:1)).
           DISPLAY "NG=" FUNCTION ORD(NG(1:1)) " "
               FUNCTION ORD(NG(4:1)).
           DISPLAY "NV=[" NV "]".
           DISPLAY "B=[" B "]".
           GOBACK.
END PROGRAM PB152BG.
*>--- test
*> id: pb152_options_initialize_sections
*> rules: [GR-11.9.10.4-2, GR-11.9.10.4-3, GR-13.5.4-3]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB152 - SECTION SELECTIVITY: the half of 11.9.10 that had NEVER EXECUTED.
      *>
      *> The binder has always built OptionsInitialize.Sections - including 11.9.10.4 GR1's "If ALL is
      *> specified, LOCAL-STORAGE, SCREEN, and WORKING-STORAGE apply" fold - and NOTHING read it. GR2/GR3/GR4
      *> route the three sections separately ("If LOCAL-STORAGE is specified, all data items in the
      *> local-storage section are initialized as indicated in the rules for initial state", and likewise for
      *> SCREEN and WORKING-STORAGE), so a clause naming ONE section must fill that section and LEAVE THE
      *> OTHERS at their no-clause baseline.
      *>
      *> ⛔ THIS GOLDEN PROBES BOTH DIRECTIONS AND MUST KEEP DOING SO. A one-section probe passes for the wrong
      *> reason: an implementation that ignores the section list entirely and fills everything satisfies the
      *> "L is filled" half. W is the half that fails it.
      *>
      *> EXPECTED (11.9.10.4 GR2, and GR4 NOT applying):
      *>   L PIC X(4) in LOCAL-STORAGE  -> ZZZZ   (0x5A = 'Z', GR5 c)
      *>   W PIC X(4) in WORKING-STORAGE -> four SPACES, the no-clause baseline this compiler documents for a
      *>     VALUE-less alphanumeric item under 11.9.10.4 GR6 ("the content ... is undefined or specified by
      *>     the implementor")
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB152SECT.
       OPTIONS.
           INITIALIZE LOCAL-STORAGE SECTION TO X"5A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(4).
       LOCAL-STORAGE SECTION.
       01 L PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "W=[" W "]".
           DISPLAY "L=[" L "]".
           GOBACK.
END PROGRAM PB152SECT.
*>--- test
*> id: pb6336_method_ls_address_of_options_initialize
*> rules: [GR-11.9.10.4-2, GR-13.6.4-2]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB6336 - a method LOCAL-STORAGE record whose ADDRESS OF is taken lives in a per-activation cell, and
      *>   that cell starts from the SAME initial state as every other local-storage item of the activation.
      *> §2023:11.9.10.4 GR2: "If LOCAL-STORAGE is specified, all data items in the local-storage section are
      *>   initialized as indicated in the rules for initial state." (cite.py --check OK)
      *> §2023:8.6.4: local-storage "storage is allocated and set to initial state each time the runtime element
      *>   containing them is activated." (cite.py --check OK)
      *> §2023:11.9.4 GR1: a clause applies to the source element and to the source elements it contains "unless
      *>   overridden by a clause in an OPTIONS paragraph in a contained source element" (cite.py --check OK)
      *> Derivation (VALUE-less PIC X(4) items; the ADDRESS OF target R and the plain sibling Q):
      *>   ADRKCLS.M1 has its own INITIALIZE LOCAL-STORAGE TO X"41": both R and Q start AAAA at every activation,
      *>     whatever the first activation stored (the MOVE below makes the second activation prove the re-seed).
      *>   ADRKCLS.M2 has none and inherits the class clause TO X"42": both R and Q start BBBB.
      *>   ADRLCLS has no class clause and its method M4 has no OPTIONS: no background, so the alphanumeric items
      *>     are spaces (no fill leaks between classes).
       IDENTIFICATION DIVISION.
       CLASS-ID. ADRKCLS INHERITS FROM BASE.
       OPTIONS.
           INITIALIZE LOCAL-STORAGE TO X"42".
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       OPTIONS.
           INITIALIZE LOCAL-STORAGE TO X"41".
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 R.
          05 F PIC X(4).
       01 Q.
          05 G PIC X(4).
       01 P USAGE POINTER.
       PROCEDURE DIVISION.
           SET P TO ADDRESS OF R
           DISPLAY "M1 R=[" F "] Q=[" G "]"
           MOVE "zzzz" TO F
           MOVE "yyyy" TO G.
       END METHOD M1.
       METHOD-ID. M2.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 R.
          05 F PIC X(4).
       01 Q.
          05 G PIC X(4).
       01 P USAGE POINTER.
       PROCEDURE DIVISION.
           SET P TO ADDRESS OF R
           DISPLAY "M2 R=[" F "] Q=[" G "]".
       END METHOD M2.
       END OBJECT.
       END CLASS ADRKCLS.
       IDENTIFICATION DIVISION.
       CLASS-ID. ADRLCLS INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M4.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 R.
          05 F PIC X(4).
       01 Q.
          05 G PIC X(4).
       01 P USAGE POINTER.
       PROCEDURE DIVISION.
           SET P TO ADDRESS OF R
           DISPLAY "M4 R=[" F "] Q=[" G "]".
       END METHOD M4.
       END OBJECT.
       END CLASS ADRLCLS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6336.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS ADRKCLS
           CLASS ADRLCLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O1 USAGE OBJECT REFERENCE ADRKCLS.
       01 O2 USAGE OBJECT REFERENCE ADRLCLS.
       PROCEDURE DIVISION.
           INVOKE ADRKCLS "NEW" RETURNING O1
           INVOKE O1 "M1"
           INVOKE O1 "M1"
           INVOKE O1 "M2"
           INVOKE ADRLCLS "NEW" RETURNING O2
           INVOKE O2 "M4"
           GOBACK.
END PROGRAM PB6336.
*>--- test
*> id: pb152_options_initialize_tier_b
*> rules: [GR-11.9.10.4-4]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB152 - THE ARM-SPECIFIC WITNESS for the TIER-B IMAGE seed.
      *>
      *> "What fills storage that has no VALUE clause" was composed in THREE places and only one had ever been
      *> fixed. PB151 wired the ALLOCATE arm (14.9.3.4 GR8/GR9) with a fill decoder PRIVATE to PtrEmitter, so
      *> the native-field arm (PicInfo.DefaultInitializer) and THIS one - the string backing a REDEFINES class
      *> composes for its members (GroupImageCodec) - could not have reused it even if someone had tried.
      *>
      *> ⛔ WITHOUT THIS GOLDEN the image arm can be left unfixed and every other PB152 golden still passes:
      *> they all read the item through its own typed field, which the native arm seeds. R reads the SAME
      *> storage through the class's shared byte window, which only the image arm seeds. Verified by reverting
      *> the image arm alone and watching this file - and only this file - go red.
      *>
      *> EXPECTED, with INITIALIZE ALL TO X"5A" (= 'Z') in force, per 14.6.2.3.2 action 1:
      *>   GA PIC X(3), no VALUE           -> ZZZ    (3 alphanumeric positions take the fill)
      *>   R  REDEFINES G PIC X(5)         -> ZZZ followed by GC's TWO bytes. GC is PIC 9(4) COMP: its
      *>      storage is two BYTES and action 1 fills "the storage allocated" with no numeric exception
      *>      (owner decision kb/Work R53; DATA_MODEL_DESIGN D23), so both bytes are X'5A':
      *>      ORD 91 each (the byte X'5A' is the character U+005A, ordinal 90 + 1).
      *>
      *> The carrier bytes are asserted with FUNCTION ORD, not with a comparison against LOW-VALUES. 15.70.1:
      *> "The ORD function returns an integer value that is the ordinal position of argument-1 in the program
      *> collating sequence. The lowest ordinal position is 1." - so ORD of a byte b is b + 1. The
      *> comparison spelling was avoided DELIBERATELY while kb/Work PB297 was open: a reference-modified operand
      *> compared against the figurative LOW-VALUE/HIGH-VALUE answered WRONG whenever the ref-mod length differed
      *> from the base item's width.  PB297 is FIXED; ORD is kept here as an INDEPENDENT second channel.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB152TIERB.
       OPTIONS.
           INITIALIZE ALL TO X"5A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 GA PIC X(3).
          05 GC PIC 9(4) COMP.
       01 R REDEFINES G PIC X(5).
       01 W-N PIC 9.
       01 W-O PIC 9(5).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "GA=[" GA "]".
           MOVE 0 TO W-N.
           IF R(1:3) = "ZZZ" MOVE 1 TO W-N END-IF.
           DISPLAY "IMG-FILL=" W-N.
           MOVE FUNCTION ORD(R(4:1)) TO W-O.
           DISPLAY "IMG-CARRIER-B4=" W-O.
           MOVE FUNCTION ORD(R(5:1)) TO W-O.
           DISPLAY "IMG-CARRIER-B5=" W-O.
           GOBACK.
END PROGRAM PB152TIERB.
*>--- test
*> id: pb152_options_initialize_arm_agreement
*> rules: [GR-11.9.10.4-4, GR-11.9.10.4-5, GR-14.9.3.4-8]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB152 - THE ONE-RULE-ONE-PLACE WITNESS: all three arms that consume the OPTIONS INITIALIZE
      *> clause must produce the SAME specified-fill-character.
      *>
      *> "What fills storage that has no VALUE clause" was composed in three places:
      *>   1. the ALLOCATE arm      - 14.9.3.4 GR8/GR9, landed by kb/Work PB151
      *>   2. the native-field arm  - the initial state of a WORKING-STORAGE item (14.6.2.3.2 action 1)
      *>   3. the Tier-B image arm  - the same item read through a REDEFINES window
      *> Arm 1 landed with its fill decoder PRIVATE to PtrEmitter, and that private copy carried its OWN map of
      *> 11.9.10.4 GR5 - which spelled HIGH-VALUES as U+FFFF while every other HIGH-VALUE in the compiler was the
      *> program collating sequence's highest character (8.3.3.6.4 GR6), then U+00FF under the native sequence. One
      *> rule, two places, TWO DIFFERENT ANSWERS, and the arm with the private copy was the one that disagreed
      *> with the rest of the compiler. This golden is what makes that impossible to reintroduce: it asks all
      *> three arms the same question in one program and compares each against the figurative constant the rule
      *> names, so an arm that keeps its own map fails HERE rather than in a user's program.
      *>
      *> EXPECTED: WS=1 IMG=65536 ALLOC=1 - every arm fills with the alphanumeric high value.
      *>
      *> The IMAGE arm is asserted with FUNCTION ORD rather than a comparison because, when it was written,
      *> `IF R(1:3) = HIGH-VALUES` ran into kb/Work PB297 - a reference-modified operand compared against the
      *> figurative HIGH-VALUE/LOW-VALUE answered wrong when the ref-mod length differed from the base item's
      *> width.  PB297 is FIXED; ORD stays as an independent channel. 15.70.1: "The ORD function returns an
      *> integer value that is the ordinal position of argument-1 in the program collating sequence. The lowest
      *> ordinal position is 1." Under the native sequence the ordinal is the character's position + 1, so the
      *> alphanumeric high value U+FFFF - the highest of the 65,536 native characters (owner decision kb/Work R52)
      *> - is ordinal 65536.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB152ARMS.
       OPTIONS.
           INITIALIZE ALL TO HIGH-VALUES.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 GA PIC X(3).
          05 GC PIC 9(4) COMP.
       01 R REDEFINES G PIC X(5).
       01 P USAGE POINTER.
       01 B3 PIC X(3) BASED.
       01 W-N PIC 9.
       01 W-O PIC 9(5).
       PROCEDURE DIVISION.
       MAIN.
           MOVE 0 TO W-N.
           IF GA = HIGH-VALUES MOVE 1 TO W-N END-IF.
           DISPLAY "WS=" W-N.
           MOVE FUNCTION ORD(R(1:1)) TO W-O.
           DISPLAY "IMG=" W-O.
           ALLOCATE 3 CHARACTERS RETURNING P.
           SET ADDRESS OF B3 TO P.
           MOVE 0 TO W-N.
           IF B3 = HIGH-VALUES MOVE 1 TO W-N END-IF.
           DISPLAY "ALLOC=" W-N.
           GOBACK.
END PROGRAM PB152ARMS.
*>--- test
*> id: pb152_options_initialize_figurative
*> rules: [GR-11.9.10.4-5]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB152 - ISO 11.9.10.4 GR5's FOUR FIGURATIVE fill arms, one runtime element each because a
      *> source unit may carry only one OPTIONS paragraph. (GR5 c, literal-1, is pb152_options_initialize_
      *> background's subject.) GR5: "The character following 'TO' creates the specified-fill-character."
      *>   a) "If BINARY ZEROES is specified, a string of binary zeros is the specified-fill-character."
      *>   b) "If HIGH-VALUES is specified, the alphanumeric high value character is the specified-fill-
      *>      character."
      *>   d) "If LOW-VALUES is specified, the alphanumeric low value character is the specified-fill-
      *>      character."
      *>   e) "If SPACES is specified, the alphanumeric space is the specified-fill-character."
      *>
      *> Each subprogram lays its fill over a VALUE-LESS PIC X(4) (14.6.2.3.2 action 1) and compares the whole
      *> item against the figurative constant the rule names. Comparisons are on the WHOLE item, never on a
      *> reference modification.  That was because kb/Work PB297 was open - a ref-mod compared against
      *> LOW-VALUE/HIGH-VALUE answered wrong when the lengths differed.  PB297 is FIXED; the whole-item
      *> spelling stays because it is what 8.3.3.6.4 GR2 is being asserted over here.
      *>
      *> BINARY ZEROES and LOW-VALUES coincide for this compiler: the alphanumeric low value of the UTF-16
      *> repertoire IS U+0000, which is also the binary zero. The two arms are still written separately - they
      *> are two different rules, and a fill map that dropped one of them would otherwise pass.
      *>
      *> EXPECTED: BZ=1 HV=1 LV=1 SP=1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB152FIGMAIN.
       PROCEDURE DIVISION.
       MAIN.
           CALL "PB152FIGBZ".
           CALL "PB152FIGHV".
           CALL "PB152FIGLV".
           CALL "PB152FIGSP".
           GOBACK.
       END PROGRAM PB152FIGMAIN.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB152FIGBZ.
       OPTIONS.
           INITIALIZE ALL TO BINARY ZEROES.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(4).
       01 W-N PIC 9.
       PROCEDURE DIVISION.
       P.
           MOVE 0 TO W-N.
           IF A = LOW-VALUES MOVE 1 TO W-N END-IF.
           DISPLAY "BZ=" W-N.
       END PROGRAM PB152FIGBZ.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB152FIGHV.
       OPTIONS.
           INITIALIZE ALL TO HIGH-VALUES.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(4).
       01 W-N PIC 9.
       PROCEDURE DIVISION.
       P.
           MOVE 0 TO W-N.
           IF A = HIGH-VALUES MOVE 1 TO W-N END-IF.
           DISPLAY "HV=" W-N.
       END PROGRAM PB152FIGHV.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB152FIGLV.
       OPTIONS.
           INITIALIZE ALL TO LOW-VALUES.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(4).
       01 W-N PIC 9.
       PROCEDURE DIVISION.
       P.
           MOVE 0 TO W-N.
           IF A = LOW-VALUES MOVE 1 TO W-N END-IF.
           DISPLAY "LV=" W-N.
       END PROGRAM PB152FIGLV.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB152FIGSP.
       OPTIONS.
           INITIALIZE ALL TO SPACES.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(4).
       01 W-N PIC 9.
       PROCEDURE DIVISION.
       P.
           MOVE 0 TO W-N.
           IF A = SPACES MOVE 1 TO W-N END-IF.
           DISPLAY "SP=" W-N.
       END PROGRAM PB152FIGSP.
*>--- test
*> id: pb152-options-initialize-below-2023
*> rules: [GR-11.9.10.4-6]
*> portable: unverified
*>---
*> The OPTIONS INITIALIZE clause is a COBOL-2023 addition (Annex E.3.3 item 33), and the introduction
*> gate that says so must keep firing below 2023 after kb/Work PB152 gave the clause its data-division
*> consumers. The fill literal here is the CONFORMING X"5A" spelling precisely so that the only thing
*> this fixture can be rejected for is the edition gate - a fixture that also violated 11.9.10.3 SR1
*> would pass for the wrong reason if the gate ever stopped firing.
*>
*> This is the edition-gate half of the PB152 landing's obligation: the new BEHAVIOUR is a >= 2023
*> branch (below 2023 the clause cannot be written, so the no-clause space/zero seed remains the
*> conformant realization of 11.9.10.4 GR6 there), and nothing about the fill work may disturb the
*> introduction gate.
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGPB152C.
OPTIONS.
    INITIALIZE ALL TO X"5A".
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC X(4).
PROCEDURE DIVISION.
MAIN.
    DISPLAY A.
    STOP RUN.
*>--- test
*> id: pb6336-method-options-initialize-below-2023
*> rules: [GR-11.9.10.4-6]
*> portable: unverified
*>---
*> The OPTIONS INITIALIZE clause is a COBOL-2023 addition (Annex E.3.3 item 33); a METHOD's own OPTIONS paragraph
*> carries it through the same introduction gate (kb/Work PB6336 moved the method's options scope earlier in the
*> method emitter, and that must not let the clause past the gate). The fill literal is the conforming X"41" spelling
*> so the only thing this fixture can be refused for is the edition gate.
IDENTIFICATION DIVISION.
CLASS-ID. NEGPB6336K INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
IDENTIFICATION DIVISION.
OBJECT.
PROCEDURE DIVISION.
METHOD-ID. M1.
OPTIONS.
    INITIALIZE LOCAL-STORAGE TO X"41".
DATA DIVISION.
LOCAL-STORAGE SECTION.
01 F PIC X(3).
PROCEDURE DIVISION.
    DISPLAY F.
END METHOD M1.
END OBJECT.
END CLASS NEGPB6336K.
*>--- test
*> id: pb152_options_initialize_external
*> rules: [GR-11.9.10.4-7]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB152 - ISO 11.9.10.4 GR7, the EXCLUSION: "External items in the Working-storage section are
      *> not initialized when runtime elements are put into the initial state, except for those with the
      *> CONSTANT RECORD clause."
      *>
      *> An EXTERNAL record's storage is shared across the whole run unit and outlives any one runtime
      *> element's initial state, so the background must NOT be laid over it. The CONSTANT RECORD case is the
      *> stated exception - its content IS its initialization (13.18.15.4 GR1) - and it is written here as the
      *> POSITIVE half, so the exclusion cannot be implemented as a blanket "skip everything EXTERNAL".
      *>
      *> EXPECTED, with INITIALIZE ALL TO X"5A" in force:
      *>   E  EXTERNAL PIC X(4), no VALUE   -> four SPACES (GR7: not initialized; the baseline stands)
      *>   P  PIC X(4), no VALUE            -> ZZZZ        (an ordinary working-storage item IS filled)
      *>   CT EXTERNAL CONSTANT RECORD      -> its own content, "kv" padded (GR7's exception; 13.18.15.4 GR1
      *>      initializes it as though by INITIALIZE ... TO VALUE THEN TO DEFAULT)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB152EXT.
       OPTIONS.
           INITIALIZE ALL TO X"5A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E IS EXTERNAL PIC X(4).
       01 P PIC X(4).
      *> 13.16.3 SR13 requires an EXTERNAL CONSTANT RECORD to name a STRONGLY typed definition at 2023.
       01 CTT TYPEDEF STRONG IS EXTERNAL.
          05 CT-K PIC X(4) VALUE "kv".
       01 CT IS EXTERNAL CONSTANT RECORD TYPE CTT.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "E=[" E "]".
           DISPLAY "P=[" P "]".
           DISPLAY "CTK=[" CT-K IN CT "]".
           GOBACK.
END PROGRAM PB152EXT.
*>--- test
*> id: pb152-options-initialize-fill-literal-not-hex
*> rules: [SR-11.9.10.3-1]
*> portable: unverified
*>---
*> ISO 11.9.10.3 SR1 (kb/Work PB152): "Literal-1 shall specify a one-byte hexadecimal-alphanumeric
*> literal."
*>
*> ⛔ "Hexadecimal-alphanumeric literal" is a DEFINED TERM, not loose wording for "a short quoted
*> literal". 8.3.3.2.2 gives the alphanumeric literal exactly TWO general formats - format 1 ("..."
*> or '...') and format 2 (X"..." or X'...') - and "hexadecimal-alphanumeric" names FORMAT 2. So a
*> one-character format-1 literal is NOT admitted however short it is; X"5A" is the conforming
*> spelling of the same byte. This is the one place a natural reading of SR1 diverges from what it
*> says, and it is why the rule needed reading rather than paraphrasing.
*>
*> Measured before the screen: the decoder took raw[0] for ANY shape, so this compiled and silently
*> filled with 'Z'.
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGPB152A.
OPTIONS.
    INITIALIZE ALL TO "Z".
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC X(4).
PROCEDURE DIVISION.
MAIN.
    DISPLAY A.
    STOP RUN.
