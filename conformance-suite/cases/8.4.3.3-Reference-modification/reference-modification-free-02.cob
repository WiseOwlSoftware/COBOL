*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb6304-inline-invocation-ref-mod-out-of-range
*> rules: [GR-8.4.3.3.4-5]
*> portable: unverified
*>---
      *> kb/Work PB6304. ISO 8.4.3.3.4 GR5b: leftmost-position is a position of the item, and GR5c: "The sum of
      *> leftmost-position and length minus the value one shall be less than or equal to the number of positions in
      *> the data item referenced by identifier-1" (cite.py OK); a violation is the fatal EC-BOUND-REF-MOD, and
      *> with checking not enabled a literal violation is refused at compile time (COBOL2670, kb/Work PB1707 part 1).
      *> The invocation's temporary is PIC X(8), so (20:5) starts past it, as W (20:5) over a PIC X(8) item is refused.
      *> The inline path never asked the literal range screen and compiled this clean.
      *> WHY THE LEG FAILS. A reference modifier read without the screen accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6304RANGE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB6304ACCC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A1 USAGE OBJECT REFERENCE PB6304ACCC.
       01 W3 PIC X(3).
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB6304ACCC "NEW" RETURNING A1.
           MOVE A1 :: "GETNAME" (20:5) TO W3.
           STOP RUN.
       END PROGRAM PB6304RANGE.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB6304ACCC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. GETNAME.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-NAME PIC X(8).
       PROCEDURE DIVISION RETURNING LK-NAME.
       MAIN.
           MOVE "ACCOUNT" TO LK-NAME.
       END METHOD GETNAME.
       END OBJECT.
       END CLASS PB6304ACCC.
*>--- test
*> id: pb70-refmod-group-noninteger-numeric-sender
*> rules: [GR-8.4.3.3.4-6]
*> portable: unverified
*>---
      *> ISO 8.4.3.3.4 GR6: the unique data item a reference modification creates over a GROUP is an
      *> ELEMENTARY item of category alphanumeric - so 14.9.25.3 Table 16 governs a MOVE into it, and a
      *> noninteger numeric sender does not move to an alphanumeric receiver (SR10). kb/Work PB70: the
      *> receiver-category reader answered "group" for a group ref-mod (a conversion-free GR4 copy, no
      *> Table-16 check); the ref-mod view now answers alphanumeric first - COBOL0819.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB70NTABLE16.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GP.
          05 GA PIC X(2).
          05 GB PIC 9(3).
       PROCEDURE DIVISION.
           MOVE 1.5 TO GP(1:2).
           STOP RUN.
*>--- test
*> id: pb1380-renames-alias-binary-ref-mod
*> rules: [SR-8.4.3.3.3-1]
*> portable: unverified
*>---
      *> kb/Work PB1380 - a no-THROUGH level-66 RENAMES alias takes ALL of
      *> data-name-2's data attributes (ISO 13.18.45.4 GR1: "all of the data
      *> attributes of data-name-2 become the data attributes of
      *> data-name-1"), so reference-modifying it is reference-modifying a
      *> numeric item of USAGE BINARY, which 8.4.3.3.3 SR1 does not admit
      *> ("a numeric data item of usage display or national that is not
      *> subordinate to a strongly-typed group item"). Before the fix the
      *> resolver returned the alias's place BEFORE the SR1 screen and
      *> the reference modifier, so this compiled clean and moved the
      *> whole item. Expected: COBOL1647.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGPB1380RMBIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T PIC X(6).
       01 G.
          05 GB PIC 9(4) COMP VALUE 12.
          05 G2 PIC X(3) VALUE "HHH".
       66 RB RENAMES GB.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE RB (1:2) TO T.
           STOP RUN.
*>--- test
*> id: pb70-refmod-binary-item
*> rules: [SR-8.4.3.3.3-1]
*> portable: unverified
*>---
      *> ISO 8.4.3.3.3 SR1: a numeric item may be identifier-1 only "of usage display or national"; a BINARY
      *> (COMP) item has no character positions to modify. kb/Work PB70: this was a run-time NotImplemented on
      *> a sending ref-mod and a SILENT no-op on a receiving one; COBOL1647 at bind now.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB70NBINARY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CB PIC 9(4) COMP.
       01 R PIC X(4).
       PROCEDURE DIVISION.
           MOVE R TO CB(1:2).
           STOP RUN.
*>--- test
*> id: pb70-refmod-index-item
*> rules: [SR-8.4.3.3.3-1]
*> portable: unverified
*>---
      *> ISO 8.4.3.3.3 SR1 lists the items identifier-1 may reference; an index data item (class index,
      *> 13.18.60) is not among them. kb/Work PB70: COBOL1647 at bind (a run-time NotImplemented before).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB70NINDEX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 IX USAGE INDEX.
       01 R PIC X(4).
       PROCEDURE DIVISION.
           MOVE IX(1:1) TO R.
           STOP RUN.
*>--- test
*> id: pb70-refmod-leaf-under-strong-group
*> rules: [SR-8.4.3.3.3-1]
*> portable: unverified
*>---
      *> ISO 8.4.3.3.3 SR1: "a numeric data item of usage display or national that is not subordinate to a
      *> strongly-typed group item" - the numeric leaf of a STRONG typed group is excluded (an alphanumeric leaf
      *> under the same group is admitted: bullet 3 carries no such restriction). kb/Work PB70: COBOL1647.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB70NSTRONGLEAF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ST-T TYPEDEF STRONG.
          05 SA PIC X(2).
          05 SB PIC 9(3).
       01 ST TYPE ST-T.
       01 R PIC X(4).
       PROCEDURE DIVISION.
           MOVE SA OF ST (1:1) TO R.
           MOVE SB OF ST (1:1) TO R.
           STOP RUN.
*>--- test
*> id: pb70-refmod-strong-group
*> rules: [SR-8.4.3.3.3-1]
*> portable: unverified
*>---
      *> ISO 8.4.3.3.3 SR1: identifier-1 may be "a group item that is neither a strongly-typed group nor a
      *> variable-length group" - a STRONG typed group is excluded. kb/Work PB70: every SR1 exclusion used to
      *> fall to a run-time NotImplemented (a sending ref-mod) or a silent drop (a receiving one); it is a
      *> bind-time rejection now, COBOL1647.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB70NSTRONG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ST-T TYPEDEF STRONG.
          05 SA PIC X(2).
          05 SB PIC 9(3).
       01 ST TYPE ST-T.
       01 R PIC X(4).
       PROCEDURE DIVISION.
           MOVE ST(1:2) TO R.
           STOP RUN.
*>--- test
*> id: pb70_group_reference_modification
*> rules: [SR-8.4.3.3.3-1, GR-8.4.3.3.4-2, GR-8.4.3.3.4-6, GR-13.18.38.4-8]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB70. ISO §2023:8.4.3.3.3 SR1 admits as identifier-1 of a reference
      *> modification "an alphanumeric group item" and "a group item that is
      *> neither a strongly-typed group nor a variable-length group";
      *> §2023:8.4.3.3.4 GR6 makes the unique data item an ELEMENTARY item without
      *> the JUSTIFIED clause, of class and category alphanumeric for a group.
      *> Before this the resolver's category gate returned null for every group:
      *> a SENDING group ref-mod (MOVE source, relation, DISPLAY, ORD/LENGTH
      *> argument) died at run time with NotImplemented, and a RECEIVING one
      *> (`MOVE "Z" TO TB(2:1)`) was a SILENT no-op — the receiver was dropped
      *> from the list. Expected values are the positional character semantics:
      *> the group's positions are its leaves' images in declaration order
      *> (USAGE §2023:13.18.60.4 GR4 / MOVE §2023:14.9.25.4 GR4 — no conversion), a slice is a
      *> substring of that image, and a store splices the slice back.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB70GRPREFMOD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TB.
          05 EL PIC X OCCURS 3.
       01 GP.
          05 GA PIC X(2) VALUE "AB".
          05 GB PIC 9(3) VALUE 123.
          05 GC PIC X(2) VALUE "YZ".
       01 OG.
          05 OC PIC 9 VALUE 2.
          05 OE PIC X OCCURS 1 TO 5 DEPENDING ON OC.
       01 OK1 PIC X.
       01 OK2 PIC X.
       01 R  PIC X(4).
       01 N  PIC 9(4).
       01 CNT PIC 99.
       PROCEDURE DIVISION.
      *> 1 — the note's repro: a group ref-mod as a MOVE source (§2023:8.4.3.3.3 SR1 bullet 3).
           MOVE "ABC" TO TB.
           MOVE TB(1:1) TO EL(3).
           DISPLAY "T1 [" TB "]".
      *> 2 — the receiving side, in a multi-receiver MOVE: every receiver is written.
           MOVE "Z" TO OK1 TB(2:1) OK2.
           DISPLAY "T2 [" OK1 "][" TB "][" OK2 "]".
      *> 3-4 — a relation operand and a DISPLAY operand over a group with a numeric leaf
      *> (the leaf's image is its zoned digits — §2023:8.4.3.3.4 GR2 posture over the group).
           IF GP(2:2) = "B1" DISPLAY "T3 EQ" ELSE DISPLAY "T3 NE [" GP(2:2) "]" END-IF.
           DISPLAY "T4 [" GP(3:3) "]".
      *> 5-6 — function arguments: ORD (§2023:15.70 — 'A' is ordinal 66) and LENGTH (§2023:15.50 — the slice's positions).
           COMPUTE N = FUNCTION ORD(GP(1:1)) - 1.
           DISPLAY "T5 ORD-1=" N.
           COMPUTE N = FUNCTION LENGTH(GP(2:4)).
           DISPLAY "T6 LEN=" N.
      *> 7-8 — receiving stores that cross leaf boundaries: the splice lands positionally, no conversion (GR4).
           MOVE "PQ" TO GP(6:2).
           DISPLAY "T7 [" GP "] GC=[" GC "]".
           MOVE "12" TO GP(3:3).
           DISPLAY "T8 [" GP "] GB=[" GB "]".
      *> 9-10 — INSPECT identifier-1 as a group slice (§2023:14.9.22.3 SR1; the ref-mod is an alphanumeric item).
           INSPECT GP(1:2) REPLACING ALL "A" BY "a".
           DISPLAY "T9 [" GP "]".
           INSPECT GP(1:7) TALLYING CNT FOR ALL "2".
           DISPLAY "T10 CNT=" CNT.
      *> 11-12 — a MOVE source into a shorter/longer receiver; an UNSTRING sending operand (§2023:14.9.48.3 SR2 —
      *> category alphanumeric, which the GR6 unique item is).
           MOVE ALL "-" TO R.
           MOVE GP(2:3) TO R.
           DISPLAY "T11 R=[" R "]".
           UNSTRING GP(1:5) DELIMITED BY "1" INTO R.
           DISPLAY "T12 R=[" R "]".
      *> 13-14 — a figurative into a group slice; an UNSTRING receiver (§2023:14.9.48.4 GR11 — the MOVE rules).
           MOVE SPACES TO GP(1:2).
           DISPLAY "T13 [" GP "]".
           MOVE "uv" TO R.
           UNSTRING R DELIMITED BY SPACE INTO GP(6:2).
           DISPLAY "T14 [" GP "]".
      *> 15-18 — a group slice as a function argument's operand and a MOVE receiver, a class condition
      *> (§2023:8.8.4.4 — "8V" is not alphabetic), and an EVALUATE subject.
           MOVE "260818" TO GP(1:6).
           MOVE FUNCTION UPPER-CASE(GP(6:2)) TO GP(1:2).
           DISPLAY "T16 [" GP "]".
           IF GP(1:2) IS ALPHABETIC DISPLAY "T17 ALPHABETIC"
              ELSE DISPLAY "T17 NOT ALPHABETIC" END-IF.
           EVALUATE GP(1:2)
              WHEN "UV" DISPLAY "T18 WHEN UV"
              WHEN OTHER DISPLAY "T18 OTHER"
           END-EVALUATE.
      *> 19-20 — an occurs-depending group (a FIXED-length group per §2023:8.5.1.12 — SR1 admits it): the
      *> operand is its CURRENT-count part (§2023:13.18.38.4 GR8, three positions here), so a store past it
      *> lands only in the current positions and a slice inside it reads/writes normally.
           MOVE "12345" TO OG(2:5).
           DISPLAY "T19 [" OG "]".
           MOVE "1" TO OG(3:1).
           DISPLAY "T20 [" OG(1:3) "]".
           GOBACK.
END PROGRAM PB70GRPREFMOD.
*>--- test
*> id: pb8-refmod-numeric-function
*> rules: [SR-8.4.3.3.3-2]
*> portable: unverified
*>---
      *> ISO 8.4.3.3.3 SR2: "If identifier-1 is a function-identifier, it shall reference an alphanumeric,
      *> boolean, or national function." PI (15.73) is a NUMERIC function, so its result has no character
      *> positions for 8.4.3.3.4 GR4 to number and it cannot be reference-modified. Before PB8 this shape was
      *> a COBOL0001 parse error, so the class question could not even be asked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8NEGNUM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T PIC X(2).
       PROCEDURE DIVISION.
           MOVE FUNCTION PI (1:2) TO T
           STOP RUN.
*>--- test
*> id: pb6376-function-strong-group-result-ref-mod
*> rules: [SR-8.4.3.3.3-2, GR-8.4.3.2.4-1]
*> portable: unverified
*>---
      *> kb/Work PB6376. ISO 8.4.3.3.3 SR2: "If identifier-1 is a function-identifier, it shall reference an
      *> alphanumeric, boolean, or national function." The temporary of FUNCTION STRF takes the class and category of
      *> its RETURNING item (8.4.3.2.4 GR1), a strongly-typed group, whose class is its type-name (8.5.2.1), none of
      *> SR2's three, so its result is not reference-modified (COBOL1629). The same reference to an alphanumeric
      *> group result is legal (pb6376_function_group_result_ref_mod).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. STRF6376.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ST TYPEDEF STRONG.
          05 S1 PIC X(3).
          05 S2 PIC X(3).
       LINKAGE SECTION.
       01 R TYPE ST.
       PROCEDURE DIVISION RETURNING R.
           MOVE "ABC" TO S1 OF R
           GOBACK.
       END FUNCTION STRF6376.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6376S.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION STRF6376.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(3).
       PROCEDURE DIVISION.
           MOVE FUNCTION STRF6376 () (2:2) TO X
           STOP RUN.
       END PROGRAM PB6376S.
*>--- test
*> id: pb6376_function_group_result_ref_mod
*> rules: [SR-8.4.3.3.3-2, GR-8.4.3.2.4-1, GR-8.4.3.3.4-5]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB6376. ISO 8.4.3.3.3 SR2: "If identifier-1 is a function-identifier, it shall reference an
      *> alphanumeric, boolean, or national function." 8.4.3.2.4 GR1: a user-defined function's temporary takes
      *> "the description, class, and category" of its RETURNING item, and 8.5.2.1: "an alphanumeric group item has
      *> class and category alphanumeric" (cite.py OK). So FUNCTION GRPA, whose RETURNING item is an alphanumeric
      *> group, is an alphanumeric function, and GRPN, whose RETURNING item is a national group (13.18.29 GR2, an
      *> elementary national item of its national positions), a national one: both results are reference-modified.
      *> 8.4.3.3.4 GR5a counts the positions of the item: GRPA () (2:3) is positions 2-4 of "ABCDEF", "BCD";
      *> GRPN () (3:3) is national positions 3-5, "CDE".
      *> Fails if the result's category is read from an elementary PICTURE (a group has none, so SR2 refused it,
      *> COBOL1629), or if the group is sliced other than through its own positions.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. GRPA6376.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R.
          05 R1 PIC X(3).
          05 R2 PIC X(3).
       PROCEDURE DIVISION RETURNING R.
           MOVE "ABC" TO R1
           MOVE "DEF" TO R2
           GOBACK.
       END FUNCTION GRPA6376.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. GRPN6376.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R GROUP-USAGE NATIONAL.
          05 R1 PIC N(3).
          05 R2 PIC N(3).
       PROCEDURE DIVISION RETURNING R.
           MOVE N"ABC" TO R1
           MOVE N"DEF" TO R2
           GOBACK.
       END FUNCTION GRPN6376.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6376M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION GRPA6376
           FUNCTION GRPN6376.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(3).
       01 N PIC N(3).
       PROCEDURE DIVISION.
           MOVE FUNCTION GRPA6376 () (2:3) TO X
           DISPLAY X
           MOVE FUNCTION GRPN6376 () (3:3) TO N
           DISPLAY N
           GOBACK.
       END PROGRAM PB6376M.
*>--- test
*> id: pb8_refmod_function_result
*> rules: [SR-8.4.3.3.3-2, SR-8.4.3.3.3-4]
*> accept: [2023]
*> portable: unverified
*>---
      *> PB8 - REFERENCE-MODIFYING A FUNCTION RESULT (ISO 8.4.3.3.3 SR2).
      *> 8.4.3.1.2 Format 3 composes an identifier from `identifier-1 reference-modifier-1`, and SR2 admits a
      *> function-identifier as identifier-1: "If identifier-1 is a function-identifier, it shall reference an
      *> alphanumeric, boolean, or national function." 8.4.3.1.4 GR1 fixes the order - (f) the argument list
      *> binds to the name, THEN (g) "a reference modifier applies to the identifier on the left".
      *>
      *> Every one of these was a COBOL0001 parse error or a silent wrong answer before this fix:
      *>   FUNCTION name (r)          - zero-argument function, ref-modified          - parse error
      *>   FUNCTION name(args) (r)    - argument list, then ref-modified               - parse error
      *>   name (r)                   - keyword-omitted zero-argument, ref-modified    - wrong diagnostic (1543)
      *>   name(args) (r)             - keyword-omitted, then ref-modified             - COMPILED CLEAN, threw
      *>                                                                                 at RUN TIME
      *> The standard writes the third shape itself at D.14.3.6:
      *>   MOVE FUNCTION LOCALE-DATE (CURRENT-DATE (1:8)) TO a-date-field.
      *>
      *> EXPECTED VALUES ARE DERIVED FROM THE SPEC, and where the value is a clock they are STRUCTURAL - the
      *> PB7 convention. 15.21.3 fixes CURRENT-DATE at 21 character positions, so 8.4.3.3.4 item 5c makes
      *> (1:8) exactly 8 positions and the omitted-length (5:) exactly 21-5+1 = 17. The alphanumeric cases
      *> use UPPER-CASE/LOWER-CASE (15.97/15.57), whose results are fixed by their arguments.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8REFMODFN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY. FUNCTION ALL INTRINSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T   PIC X(3).
       01 W   PIC X(8).
       01 L   PIC 9(3).
       01 IX  PIC 9(2) VALUE 2.
       PROCEDURE DIVISION.
      *> 1 - FUNCTION keyword, argument list, then a ref-mod. 15.97.3 r1: UPPER-CASE("abcdefgh") is
      *> "ABCDEFGH"; 8.4.3.3.4 item 5b/5c: (2:3) is the 3 positions from position 2 = "BCD".
           MOVE FUNCTION UPPER-CASE("abcdefgh") (2:3) TO T
           DISPLAY "1=" T

      *> 2 - the same reference with FUNCTION omitted (8.4.3.2.3 SR2 + REPOSITORY ALL INTRINSIC). The two
      *> reference forms are the SAME reference and must give the same value.
           MOVE UPPER-CASE("abcdefgh") (2:3) TO T
           DISPLAY "2=" T

      *> 3 - a ZERO-ARGUMENT function, ref-modified. 8.4.3.2.3 SR6 gives the '(' to the argument list only
      *> when the function's definition PERMITS arguments; CURRENT-DATE (15.21.2) permits none, so this '('
      *> is the reference modifier. Length is structural: 15.21.3 = 21 positions, so (1:8) is 8.
           COMPUTE L = FUNCTION LENGTH(FUNCTION CURRENT-DATE (1:8))
           DISPLAY "3=" L

      *> 4 - the D.14.3.6 shape: the same zero-argument ref-mod with FUNCTION omitted, nested as an argument.
           COMPUTE L = FUNCTION LENGTH(CURRENT-DATE (1:8))
           DISPLAY "4=" L

      *> 5 - the OMITTED length, "to the end" (8.4.3.3.4 item 5c): 21 - 5 + 1 = 17.
           COMPUTE L = FUNCTION LENGTH(FUNCTION CURRENT-DATE (5:))
           DISPLAY "5=" L

      *> 6 - a ref-modified result used as an ARGUMENT to another function (8.4.3.2.3 SR8 admits an
      *> identifier, and Format 3 makes a ref-modified function-identifier one).
           MOVE FUNCTION LOWER-CASE(FUNCTION UPPER-CASE("abcdefgh") (2:3)) TO T
           DISPLAY "6=" T

      *> 7 - the positions are ARITHMETIC EXPRESSIONS, not just literals (8.4.3.3.3 SR4: "leftmost-position
      *> and length shall be arithmetic expressions"). IX = 2, so (IX + 1 : 3) is (3:3) = "CDE".
           MOVE FUNCTION UPPER-CASE("abcdefgh") (IX + 1:3) TO T
           DISPLAY "7=" T

      *> 8 - the whole result, ref-modified from position 1 with the length omitted: the identity slice.
           MOVE FUNCTION UPPER-CASE("abcdefgh") (1:) TO W
           DISPLAY "8=" W

      *> 9 - a NATIONAL function is admitted by SR2 alongside alphanumeric. 15.66 NATIONAL-OF returns a
      *> national result; 8.4.3.3.4 GR1/GR6 count its positions in national character positions.
           MOVE FUNCTION DISPLAY-OF(FUNCTION NATIONAL-OF("abcdefgh") (2:3)) TO T
           DISPLAY "9=" T

      *> 10-12 - THE OPERAND CHANNELS. 8.4.3.3.3 SR5: "reference modification is allowed anywhere an identifier
      *> referencing a data item of class alphanumeric, boolean, or national is permitted", and 8.4.3.1.2
      *> Format 1 makes a function-identifier an identifier - so every general-operand position admits one.
      *> Each of these binds through a DIFFERENT entry point (AcceptDisplayBinder, StringUnstringBinder, the
      *> condition binder), which is exactly what a wrapper node around the call would have broken silently.
           DISPLAY "10=" FUNCTION UPPER-CASE("abcdefgh") (2:3)
           MOVE SPACES TO W
           STRING FUNCTION UPPER-CASE("abcdefgh") (2:3) DELIMITED BY SIZE
                  "-" DELIMITED BY SIZE INTO W
           DISPLAY "11=" W
           IF FUNCTION UPPER-CASE("abcdefgh") (2:3) = "BCD"
              DISPLAY "12=OK"
           ELSE
              DISPLAY "12=BAD"
           END-IF
           GOBACK.
END PROGRAM PB8REFMODFN.
