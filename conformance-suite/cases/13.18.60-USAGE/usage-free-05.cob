*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb183-usage-objref-in-group
*> rules: [SR-13.18.60.3-14]
*> portable: unverified
*>---
*> ISO 13.18.60.3 SR14 - the OBJECT REFERENCE category. One fixture per rejecting category: a single
*> case cannot distinguish which of SR14's phrases the screen's class predicate actually covers, and
*> a class predicate that silently lost one member would still pass every other fixture here.
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGPB183B.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 G.
   05 O USAGE OBJECT REFERENCE.
   05 F PIC X(4).
PROCEDURE DIVISION.
MAIN.
    SET O TO NULL.
    STOP RUN.
*>--- test
*> id: pb183-usage-pointer-group-usage
*> rules: [SR-13.18.60.3-14]
*> portable: unverified
*>---
*> ISO 13.18.60.3 SR14 reached through 13.18.60.4 GR1 - THE DERIVED CONSEQUENCE. GR1: "If the USAGE
*> clause is specified or implied at a group level, it applies only to each elementary item in the
*> group." So G's POINTER phrase applies to A and B, each at level 05 and subordinate to an ordinary
*> group - SR14 violations both. The verdict is reported ONCE, at the entry carrying the clause.
*>
*> This fixture is also the arm the FIRST build of the screen silently missed: DataItem.IsGroup is
*> `Pic is null && Children.Count > 0`, and ParseUsage synthesizes a pointer profile onto the header
*> before its subordinates are known, so an IsGroup-keyed test waved G through and then blessed it as
*> "a level-1 elementary pointer". The subject test is the spec's own notion instead - an entry with
*> subordinates is a group (8.5.1.3.2).
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGPB183E.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 G USAGE POINTER.
   05 A PIC X.
   05 B PIC X.
PROCEDURE DIVISION.
MAIN.
    DISPLAY "UNREACHABLE".
    STOP RUN.
*>--- test
*> id: pb183-usage-pointer-in-group
*> rules: [SR-13.18.60.3-14]
*> portable: unverified
*>---
*> ISO 13.18.60.3 SR14 (kb/Work PB183) - THE HEADLINE CASE. "A USAGE clause with the MESSAGE-TAG,
*> OBJECT REFERENCE, POINTER, FUNCTION-POINTER, or PROGRAM-POINTER phrase may be specified only for
*> an elementary data item at level 1 or an elementary data item subordinate to a type declaration
*> that includes the STRONG phrase." P is at level 05 under an ORDINARY group, so neither arm admits
*> it. Verified against the PRINTED page (folio 505) before the screen was written.
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGPB183A.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 G.
   05 P USAGE POINTER.
   05 F PIC X(4).
PROCEDURE DIVISION.
MAIN.
    SET P TO NULL.
    STOP RUN.
*>--- test
*> id: pb183-usage-pointer-in-weak-typedef
*> rules: [SR-13.18.60.3-14]
*> portable: unverified
*>---
*> ISO 13.18.60.3 SR14, second arm - THE ONCE-PER-DECLARATION FIXTURE. SR14 admits a subordinate
*> pointer only under "a type declaration that includes the STRONG phrase". W is a WEAK typedef, so
*> WP is nonconforming; and the verdict must land ONCE, at the TEMPLATE, however many TYPE W
*> reference sites exist. Two are written here for exactly that reason: a screen keyed on the
*> post-expansion strong flag rather than on the declaration-side TYPEDEF STRONG would miss the
*> template and then fire once per reference site - wrong site, wrong count, and a diagnostic naming
*> a line the programmer cannot fix.
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGPB183D.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W IS TYPEDEF.
   05 WP USAGE POINTER.
   05 WA PIC X(4).
01 V1 TYPE W.
01 V2 TYPE W.
PROCEDURE DIVISION.
MAIN.
    SET WP IN V1 TO NULL.
    SET WP IN V2 TO NULL.
    STOP RUN.
*>--- test
*> id: pb183-usage-pointer-same-as
*> rules: [SR-13.18.60.3-14]
*> portable: unverified
*>---
*> ISO 13.18.60.3 SR14 through the FOURTH usage-acquisition route - a SAME AS copy. 13.18.49 GR1
*> copies P's entry description onto Q, manufacturing a level-05 pointer inside an ordinary group.
*> Without this fixture the SAME AS arm can be left unscreened and every other PB183 fixture still
*> passes: the four routes (a written clause, 13.18.60.4 GR1 inheritance, a TYPE clone, a SAME AS
*> copy) are what the ONE ConformanceForest enumeration exists to cover, instead of a hand-written
*> copy of the rule at each site.
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGPB183F.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 P USAGE POINTER.
01 G.
   05 Q SAME AS P.
   05 F PIC X(4).
PROCEDURE DIVISION.
MAIN.
    SET Q TO NULL.
    STOP RUN.
*>--- test
*> id: pb183-usage-progptr-in-group
*> rules: [SR-13.18.60.3-14]
*> portable: unverified
*>---
*> ISO 13.18.60.3 SR14 - the PROGRAM-POINTER category, the third of the three the model can express
*> today. (FUNCTION-POINTER is staged loud at ParseUsage - the P13 prototype band - and MESSAGE-TAG
*> has no Usage member yet; a unit drift test holds both forward obligations open.)
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGPB183C.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 G.
   05 PP USAGE PROGRAM-POINTER.
   05 F PIC X(4).
PROCEDURE DIVISION.
MAIN.
    SET PP TO NULL.
    STOP RUN.
*>--- test
*> id: pb183_usage_pointer_placement_ok
*> rules: [SR-13.18.60.3-14]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB183 - the POSITIVE witnesses for both arms ISO 13.18.60.3 SR14 admits, plus the
      *> level-77 determination the screen rests on. These matter MORE than the negative fixtures:
      *> the hazard of a placement screen is over-rejection.
      *>
      *> ARM 1 - "an elementary data item at level 1": P01 / OBJ01 / PP01.
      *>
      *> LEVEL 77 SATISFIES ARM 1, and that is a derived determination, not an assumption. SR14 says
      *> "at level 1" and the standard writes "level 1 or level 77" elsewhere when it means both, so
      *> the question is real. It is settled by two texts. 8.5.1.3.2: "Three types of entries exist
      *> for which there is no true concept of level", the second being entries that specify
      *> noncontiguous working-storage, local storage and linkage data items - a 77 entry is not AT a
      *> level greater than 1, it is outside the level system, so SR14's arm cannot exclude it by
      *> level arithmetic. And 13.11.1 declares the two spellings ALTERNATIVES for one thing: "Data
      *> elements that bear no hierarchical relationship to any other data item may be described as
      *> records that are single elementary items. Alternatively, such data elements ... may be
      *> described as separate data description entries having level-number 77." SR14's evident
      *> subject is SUBORDINATION to a non-strong group, and a 77 entry is defined by having no such
      *> relationship. The surveyed implementations agree - GnuCOBOL's testsuite uses `77 ptr USAGE
      *> POINTER.` throughout.
      *>
      *> ARM 2 - "an elementary data item subordinate to a type declaration that includes the STRONG
      *> phrase": SP inside STRONGT. The test is the DECLARATION-side TYPEDEF STRONG, so a pointer
      *> member of a STRONG template is admitted at the template and its TYPE clones inherit the
      *> verdict; the weak spelling is the negative fixture pb183-usage-pointer-in-weak-typedef.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB183PLACEOK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 STRONGT IS TYPEDEF STRONG.
          05 SP USAGE POINTER.
          05 SA PIC X(4) VALUE "strg".
       01 SREC TYPE STRONGT.
       01 P01 USAGE POINTER.
       01 OBJ01 USAGE OBJECT REFERENCE.
       01 PP01 USAGE PROGRAM-POINTER.
       77 P77 USAGE POINTER.
       77 OBJ77 USAGE OBJECT REFERENCE.
       77 PP77 USAGE PROGRAM-POINTER.
       01 W-N PIC 9.
       PROCEDURE DIVISION.
       MAIN.
           SET P01 TO NULL.
           SET OBJ01 TO NULL.
           SET PP01 TO NULL.
           SET P77 TO NULL.
           SET OBJ77 TO NULL.
           SET PP77 TO NULL.
           SET SP IN SREC TO NULL.
           MOVE 0 TO W-N.
           IF P01 = NULL AND P77 = NULL MOVE 1 TO W-N END-IF.
           DISPLAY "LVL1-AND-77=" W-N.
           MOVE 0 TO W-N.
           IF SP IN SREC = NULL MOVE 1 TO W-N END-IF.
           DISPLAY "STRONG-MEMBER=" W-N.
           DISPLAY "SA=" SA IN SREC.
           GOBACK.
END PROGRAM PB183PLACEOK.
*>--- test
*> id: pb3129-type-pointer-in-weak-group
*> rules: [SR-13.18.60.3-14]
*> portable: unverified
*>---
      *> kb/Work PB3129 - ISO 13.18.60.3 SR14: a USAGE clause with the POINTER or PROGRAM-POINTER phrase
      *> "may be specified only for an elementary data item at level 1 or an elementary data item subordinate
      *> to a type declaration that includes the STRONG phrase". 13.18.57.4 GR1: "The effect of the TYPE
      *> clause is as though the data description identified by type-name-1 had been coded in place of the
      *> TYPE clause", so A is as though 05 A USAGE PROGRAM-POINTER were written in the ordinary group G,
      *> exactly as 05 Q SAME AS a level-1 pointer is (13.18.49.4 GR1, the same words); WP inside the WEAK
      *> type declaration W is the template spelling of the same placement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3129NEG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PT IS TYPEDEF USAGE PROGRAM-POINTER.
       01 DT IS TYPEDEF USAGE POINTER.
       01 W IS TYPEDEF.
          05 WP TYPE DT.
       01 G.
          05 A TYPE PT.
          05 X PIC X(3).
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb3129_type_pointer_placement_ok
*> rules: [SR-13.18.60.3-14]
*> accept: [2002]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB3129 - where a pointer-class TYPE entry may stand, and the
      *> group that holds one crossing a CALL through a prototype pair.
      *> 13.18.60.3 SR14: a USAGE clause with the POINTER or PROGRAM-POINTER
      *> phrase "may be specified only for an elementary data item at level 1
      *> or an elementary data item subordinate to a type declaration that
      *> includes the STRONG phrase", and 13.18.57.4 GR1 makes a TYPE entry
      *> "as though the data description identified by type-name-1 had been
      *> coded in place of the TYPE clause". So L1 (level 1), L7 (level 77)
      *> and S-P (under the STRONG ST) are legal; the same TYPE at level 05 of
      *> an ordinary group is not (negative pb3129-type-pointer-in-weak-group).
      *> 14.8.2.2: a strongly-typed group formal and argument "shall be of the
      *> same type" - G and L-G are both TYPE ST, the prototype and the
      *> definition describe L-G alike (10.6.2 SR2), and BY REFERENCE the
      *> callee works on the caller's storage (14.2.3 GR8): it sees the null
      *> S-P and "INN", and the caller then sees the "OUT" it moved.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3129Q IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       PROCEDURE DIVISION USING L-X.
       END PROGRAM PB3129Q.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3129PX IS PROTOTYPE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM PB3129Q.
       DATA DIVISION.
       LINKAGE SECTION.
       01 T1 IS TYPEDEF USAGE PROGRAM-POINTER TO PB3129Q.
       01 ST IS TYPEDEF STRONG.
          05 S-P TYPE T1.
          05 S-X PIC X(3).
       01 L-G TYPE ST.
       PROCEDURE DIVISION USING L-G.
       END PROGRAM PB3129PX.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3129M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM PB3129Q
           PROGRAM PB3129PX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T1 IS TYPEDEF USAGE PROGRAM-POINTER TO PB3129Q.
       01 DT IS TYPEDEF USAGE POINTER.
       01 ST IS TYPEDEF STRONG.
          05 S-P TYPE T1.
          05 S-X PIC X(3).
       01 G TYPE ST.
       01 L1 TYPE DT.
       77 L7 TYPE DT.
       PROCEDURE DIVISION.
       MAIN-P.
           SET L1 TO NULL
           SET L7 TO L1
           IF L7 = NULL DISPLAY "L7 NULL" END-IF
           SET S-P IN G TO NULL
           MOVE "INN" TO S-X IN G
           CALL PB3129PX USING G
           DISPLAY "AFTER " S-X IN G
           STOP RUN.
       END PROGRAM PB3129M.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3129PX.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM PB3129Q.
       DATA DIVISION.
       LINKAGE SECTION.
       01 T1 IS TYPEDEF USAGE PROGRAM-POINTER TO PB3129Q.
       01 ST IS TYPEDEF STRONG.
          05 S-P TYPE T1.
          05 S-X PIC X(3).
       01 L-G TYPE ST.
       PROCEDURE DIVISION USING L-G.
       MAIN-P.
           IF S-P IN L-G = NULL DISPLAY "PX NULL " S-X IN L-G END-IF
           MOVE "OUT" TO S-X IN L-G
           GOBACK.
       END PROGRAM PB3129PX.
*>--- test
*> id: pb4705-usage-pointer-same-as-group
*> rules: [SR-13.18.60.3-14]
*> portable: unverified
*>---
*> ISO 13.18.60.3 SR14 through a SAME AS copy of a level-1 GROUP (13.18.49.3 SR7 admits only an elementary item or a
*> level 1 group). 13.18.49.4 GR1 reproduces PG's members under PC and under Q, so PP stands at level 05 in three
*> places; the rule is violated by the ONE written member, and the compiler reports it once, where it is written
*> (kb/Work PB4705: it used to add a COBOL1724 per copy at that same position). The refusal is the fixture; the
*> report count is pinned by UsageDeclarationPlacementMatrixTests.ASameAsCopyOfAViolatingGroup_AddsNoSecondReport.
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGPB4705.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 PG.
   05 PX PIC X(4).
   05 PP USAGE POINTER.
01 PC SAME AS PG.
01 G.
   05 Q SAME AS PG.
PROCEDURE DIVISION.
MAIN.
    STOP RUN.
*>--- test
*> id: pb544-usage-function-pointer-elementary
*> rules: [SR-13.18.60.3-14]
*> portable: unverified
*>---
      *> kb/Work PB544 — §2023:13.18.60.3 syntax rule 14's SECOND unverifiable arm, now reachable. The rule's arm B
      *> is the ELEMENTARY one: an item of one of SR14's five phrase classes at a level other than 1, not
      *> subordinate to a STRONG type declaration. Its FUNCTION-POINTER leg could not fire at all while
      *> `PictureAnalyzer.ParseUsage` staged the usage loud and left `Pic` null, so `Sr14PlacementClass` never
      *> saw the item and `05 F USAGE FUNCTION-POINTER TO proto.` was refused by the staging band rather than
      *> by SR14. USAGE FUNCTION-POINTER went LIVE with kb/Work PB452 + PB817, so the arm now reports the rule
      *> (COBOL1724) and the row's second residue has a witness.
      *> Pinned at 2014 and 2023: FUNCTION-POINTER is dated 2014 by its §2023:8.9 reservation
      *> (constructs.json usage-function-pointer-2014), so below 2014 the entry names its edition instead.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB544FPE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB544PRO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  F USAGE FUNCTION-POINTER TO PB544PRO.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
*>--- test
*> id: pb544-usage-message-tag-group
*> rules: [SR-13.18.60.3-14]
*> portable: unverified
*>---
      *> kb/Work PB544 — §2023:13.18.60.3 syntax rule 14's MESSAGE-TAG arm: "A USAGE clause with the MESSAGE-TAG,
      *> OBJECT REFERENCE, POINTER, FUNCTION-POINTER, or PROGRAM-POINTER phrase may be specified only for an
      *> elementary data item at level 1 or an elementary data item subordinate to a type declaration that
      *> includes the STRONG phrase." The screen's arm A reports at the GROUP entry, because §2023:13.18.60.4 GR1
      *> pushes the group's usage onto every elementary item in it and the entry the programmer must change
      *> is this one. Like SR4's arm, it had no reachable subject until MESSAGE-TAG joined `usageKeyword`
      *> (kb/Work PB487) — before that `01 G USAGE MESSAGE-TAG.` was a bare parse error and the row was
      *> PARTIAL on this phrase alone.
      *> Pinned at 2023: MESSAGE-TAG is an Annex E.2 item-25 COBOL-2023 addition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB544S14.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G USAGE MESSAGE-TAG.
           05  M PIC X(3).
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
