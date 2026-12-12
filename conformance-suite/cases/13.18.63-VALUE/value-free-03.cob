*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb2517-group-value-on-strong-typedef-root
*> rules: [SR-13.18.63.3-1]
*> portable: unverified
*>---
      *> kb/Work PB2517, the whole-entry arm.  ISO 13.18.63.3 SR1: "The subject of the entry shall not be a
      *> strongly-typed group item or a variable-length group."  The type declaration U carries the group-level
      *> VALUE on its own entry; a template is not a typed item (8.5.3.1), so the declaration alone conforms.
      *> V is described with a TYPE clause that references U, which specifies the STRONG phrase, so V is a
      *> strongly-typed group item (8.5.3.1, first case), and 13.18.58.4 GR3 gives it U's VALUE ("All other data
      *> description clauses and subordinate data descriptions are assumed by data defined using the type-name").
      *> W SAME AS V assumes the same description (13.18.49.4 GR1) and must NOT draw a second verdict: its source
      *> V is already in the shape and was reported where the TYPE clause composed it.
      *> Twin: pb2517-group-value-in-strong-type-reference (the VALUE on a group SUBORDINATE to the type's root).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2517N2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U IS TYPEDEF STRONG VALUE "AB".
          05 A PIC X.
          05 B PIC X.
       01 V TYPE U.
       01 W SAME AS V.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY A OF V
           STOP RUN.
*>--- test
*> id: pb2517_group_value_in_weak_type_ok
*> rules: [SR-13.18.63.3-1]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB2517's conforming counterpart.  ISO 13.18.63.3 SR1 bars a group-level VALUE on "a
      *> strongly-typed group item" -- and only that: 8.5.3.1 makes a group strongly typed when it is described with
      *> a TYPE clause that references a type declaration specifying the STRONG phrase, or is subordinate to such a
      *> group.  WEAKT is declared WITHOUT the phrase, so W1.G is not strongly typed and carries the group VALUE
      *> that 13.18.58.4 GR3 assumes from the template; 13.18.63.4 GR5 initializes the group area, so G displays AB.
      *> STRONGT is a STRONG declaration whose VALUE sits on an ELEMENTARY item (SR1 speaks of the group item only),
      *> so S1.E is initialized CD.  The strong spelling of the group-VALUE template is the negative
      *> pb2517-group-value-in-strong-type-reference.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2517WEAK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WEAKT IS TYPEDEF.
          05 G VALUE "AB".
             10 A PIC X.
             10 B PIC X.
       01 STRONGT IS TYPEDEF STRONG.
          05 E PIC X(2) VALUE "CD".
       01 W1 TYPE WEAKT.
       01 S1 TYPE STRONGT.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "G=" G OF W1 " A=" A OF W1 " B=" B OF W1.
           DISPLAY "E=" E OF S1.
           GOBACK.
END PROGRAM PB2517WEAK.
*>--- test
*> id: pb574-group-value-typedef-dynamic-length
*> rules: [SR-13.18.63.3-1]
*> portable: unverified
*>---
      *> ISO 13.18.63.3 SR1, SECOND SHAPE, REACHED THROUGH A TYPE CLAUSE: "The
      *> subject of the entry shall not be a strongly-typed group item or a
      *> variable-length group."  13.18.57.4 GR2 a) gives R the subordinate
      *> elements of T, so R has a dynamic-length elementary item subordinate to
      *> it and is a variable-length group by 8.5.1.12.1; 13.16.3 SR14 permits
      *> TYPE and VALUE in one entry, so SR1 is the rule that refuses it.
      *> The VALUE is on R's entry and the dynamic-length item on T's: neither
      *> entry carries the violation alone, which is why the screen walks the
      *> entries AS COMPOSED (kb/Work PB574 - this compiled clean when the TYPE
      *> copy dropped the DYNAMIC LENGTH clause; kb/Work PB522 fixed the copy).
      *> The dynamic-length item sits one level deeper than R's own children, so
      *> the screen's walk is the whole composed subtree.
      *> Twin: negative/pb184-group-value-variable-length-subject (inline spelling).
      *> Edition band: DYNAMIC LENGTH is COBOL-2023.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB574N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T TYPEDEF.
          05 G.
             10 D PIC X DYNAMIC LENGTH.
       01 R TYPE T VALUE "AB".
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "X"
           STOP RUN.
*>--- test
*> id: pb574_typedef_dynamic_length_composes
*> rules: [SR-13.18.63.3-1]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB574 - a TYPE clause composes a DYNAMIC LENGTH subordinate.
      *> ISO 13.18.57.4 GR2 a): the subject of a TYPE entry "is a group whose
      *> subordinate elements have the same names, descriptions, and hierarchy as
      *> the subordinate elements of type-name-1", so D IN R is a dynamic-length
      *> elementary item exactly as the inline D IN Q is, and FUNCTION LENGTH of
      *> each after MOVE "ABCDE" is 5 (8.5.1.10: a dynamic-length item's length
      *> is the length of its current content).
      *> MEASURED ON THE TREE THE NOTE WAS FILED FROM: the TYPE copy dropped the
      *> DYNAMIC LENGTH clause and D IN R answered 1 (fixed by kb/Work PB522).
      *> Twin: negative/pb574-group-value-typedef-dynamic-length (13.18.63.3 SR1
      *> reached through the same composition).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB574DYN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T TYPEDEF.
          05 D PIC X DYNAMIC LENGTH.
       01 R TYPE T.
       01 Q.
          05 D PIC X DYNAMIC LENGTH.
       PROCEDURE DIVISION.
           MOVE "ABCDE" TO D IN R.
           MOVE "ABCDE" TO D IN Q.
           DISPLAY "TYPE=" FUNCTION LENGTH(D IN R)
                   " INLINE=" FUNCTION LENGTH(D IN Q).
           DISPLAY "R=[" D IN R "]".
           GOBACK.
END PROGRAM PB574DYN.
*>--- test
*> id: pb206-bit-group-value-oversize
*> rules: [SR-13.18.63.3-10]
*> portable: unverified
*>---
      *> ISO 13.18.63.3 SR10, sentence 3: "Boolean literals in the VALUE clause of a bit group item shall not
      *> exceed the size of the group item."  GI carries GROUP-USAGE BIT, so 8.5.2.1 gives it "class and
      *> category boolean" and 13.18.29.4 GR1b treats it as though it were PICTURE 1(m) with m its bit extent -
      *> I1's two boolean positions plus I2's two, laid out by the 8.5.1.6.3 walk.  B"101010" is six.
      *> ⛔ THE THIRD ARM, AND IT WAS UNREACHABLE.  kb/Work PB207 stages a bit-packed group's VALUE loud
      *> (COBOL0899 - the 13.18.63.4 GR5 area deposit over boolean positions is not implemented), and that
      *> refusal used to run FIRST and skip the syntax rules, so this program was told the AREA RULE is
      *> unimplemented rather than that its literal is illegal.  A refusal is what is left when the source is
      *> conforming and we cannot compile it, never the first thing said about source that is not - so the
      *> refusal now runs LAST, over entries the syntax rules accepted.  THIS FIXTURE IS THE PROOF: it must
      *> report COBOL0898 and not COBOL0899.  (The 0899 stage itself is still live - a CONFORMING bit
      *> group VALUE reaches it; that stays PB207's to lift.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB206N5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GI GROUP-USAGE BIT VALUE B"101010".
          05 I1 PIC 1(2).
          05 I2 PIC 1(2).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "X"
           STOP RUN.
*>--- test
*> id: level88-alnum-value-boolean
*> rules: [SR-13.18.63.3-10, SR-13.18.63.3-24]
*> portable: unverified
*>---
*> ISO 13.18.63 SR24 -> SR10: a boolean conditional variable takes boolean literals or ZERO - a plain
*> alphanumeric literal does not conform.
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGNB09.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W-B PIC 1(2).
   88 W-ON VALUE "01".
PROCEDURE DIVISION.
MAIN.
    STOP RUN.
*>--- test
*> id: pb492-national-edited-value-literal-class
*> rules: [SR-13.18.63.3-11]
*> portable: unverified
*>---
*> ISO 1989:2023 13.18.63.3 SR5: "If the item is of category national or national-edited, literals in
*> the VALUE clause shall be national literals." The subject here is category national-edited
*> (13.18.40.4 GR10), so the alphanumeric "AB CD" is refused - COBOL0898. The legal spelling,
*> VALUE N"AB CD", is pinned by conformance:{2002,2014,2023}/pb492_national_edited.
*> reject-at omits 85 because the DECLARATION is already a COBOL-2002 introduction there
*> (conformance:cases/13.18.40-PICTURE/pb492-national-edited-at-85, COBOL0900) - a different rule and code.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB492VAL.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W-NE PIC NNBNN VALUE "AB CD".
PROCEDURE DIVISION.
MAIN.
    DISPLAY W-NE
    STOP RUN.
*>--- test
*> id: value_numeric_edited
*> rules: [SR-13.18.63.3-11]
*> accept: [2023]
*> portable: unverified
*>---
      *> Numeric-edited VALUE rework, COBOL-2023 (ISO §2023:13.18.63.3 SR6/SR11; Annex E.2
      *> item 28 + E.3.3 item 43). VCR 35: a figurative ZERO on a numeric-edited item
      *> is now treated as the numeric literal zero and EDITED per PICTURE (no longer
      *> the left-justified "0000000") — and BLANK WHEN ZERO now effects the init
      *> (NOTE 2), so NE-BWZ initializes to spaces. VCR 86: a numeric literal VALUE
      *> (NE-NUM, and the literal zero NE-LIT0 - kb/Work PB3566) is a 2023 capability,
      *> edited per the MOVE rules.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUMED-VAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NE-FIG  PIC $ZZ9.99 VALUE ZERO.
       01 NE-BWZ  PIC $ZZ9.99 BLANK WHEN ZERO VALUE ZERO.
       01 NE-LIT0 PIC $ZZ9.99 VALUE 0.
       01 NE-NUM  PIC $ZZ9.99 VALUE 12.5.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "FIG=["  NE-FIG  "]".
           DISPLAY "BWZ=["  NE-BWZ  "]".
           DISPLAY "LIT0=[" NE-LIT0 "]".
           DISPLAY "NUM=["  NE-NUM  "]".
           GOBACK.
END PROGRAM NUMED-VAL.
*>--- test
*> id: pb184-group-value-subordinate-value
*> rules: [SR-13.18.63.3-13]
*> portable: unverified
*>---
      *> ISO 13.18.63.3 SR13, SENTENCE 2: "The VALUE clause shall not be specified at subordinate levels within
      *> this group."  13.18.63.4 GR5 initializes the group AREA "without consideration for the individual
      *> elementary or group items contained within this group", so a subordinate VALUE has no defined effect;
      *> the rule forbids writing one rather than leaving the two initializations to race.
      *> MEASURED BEFORE THIS SCREEN: this compiled clean, and B's own VALUE "ZZ" was silently discarded (GV
      *> displayed "ABCD") - the right ANSWER by GR5, from source the standard does not permit, with nothing
      *> said about it.  Landed with SR14's two conjuncts because all three restrict the same subject's
      *> subtree; one screen, so a fourth case is automatic rather than a fourth unscreened arm.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB184N3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GV VALUE "ABCD".
          05 A PIC X(2).
          05 B PIC X(2) VALUE "ZZ".
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY GV
           STOP RUN.
*>--- test
*> id: pb184-group-value-justified
*> rules: [SR-13.18.63.3-14]
*> portable: unverified
*>---
      *> ISO 13.18.63.3 SR14, FIRST CONJUNCT: "If a VALUE clause is specified at the group level, subordinate
      *> items within that group shall not be described with a JUSTIFIED or SYNCHRONIZED clause".
      *> SR14 is ONE sentence carrying TWO independent restrictions, and this repo's most reproducible defect
      *> shape is a two-arm rule with one arm implemented (9 recorded instances).  This fixture is the arm that
      *> is NOT PB184's symptom, so the pair cannot drift apart: neither conjunct existed before the screen and
      *> a JUSTIFIED subordinate compiled clean.
      *> Note the scope difference the code has to respect: this conjunct says "subordinate items within that
      *> group", full stop - it is NOT narrowed to alphanumeric group items the way the usage conjunct is.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB184N2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GJ VALUE "ABCD".
          05 J1 PIC X(2) JUSTIFIED RIGHT.
          05 J2 PIC X(2).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY GJ
           STOP RUN.
*>--- test
*> id: pb184-group-value-non-display
*> rules: [SR-13.18.63.3-14, GR-13.18.63.4-5]
*> portable: unverified
*>---
      *> ISO 13.18.63.3 SR14: "If a VALUE clause is specified at the group level, subordinate items within that
      *> group shall not be described with a JUSTIFIED or SYNCHRONIZED clause, and all data items subordinate to
      *> an alphanumeric group item shall be explicitly or implicitly described with usage DISPLAY."  GV carries
      *> no GROUP-USAGE clause, is not strongly typed and is not a variable-length group, so it IS an
      *> alphanumeric group item - 13.18.29.4 GR3: "If a GROUP-USAGE clause is not specified or implied for a
      *> group item that is not strongly typed and is not a variable-length group, that group item is an
      *> alphanumeric group item"; 8.5.2.1 - "an alphanumeric group item has class and category alphanumeric".
      *> GB is COMPUTATIONAL.  (All THREE of GR3's conjuncts matter: the two the first landing dropped are
      *> exactly 13.18.63.3 SR1's population, and without them a strongly-typed or variable-length subject
      *> answered the SR14 usage arm - now COBOL1703, pb184-group-value-strong-subject and its twin.)
      *> MEASURED BEFORE THIS SCREEN (kb/Work PB184, on 99bc08c8): this program compiled CLEAN and left every
      *> occurrence of GB at ZERO - the group VALUE dropped on the floor with no diagnostic at all.
      *> PB184 was registered as a 13.18.63.4 GR5 DISTRIBUTION gap, on the reading that the byte-form leaves
      *> should each take their slice of the literal's bytes.  SR14 refutes that premise: the program is not
      *> conforming, so there is no area for the distribution to exist over.  GR5 is implemented, and correct,
      *> for the entire population SR14 admits - where every subordinate is usage DISPLAY, so the character
      *> image IS the byte image (pinned by the pb184_group_value_area golden).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB184N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GV VALUE "40537".
          05 GB PIC 9 COMP OCCURS 5.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY GB(1)
           STOP RUN.
*>--- test
*> id: pb505_table_value_geometry
*> rules: [SR-13.18.63.3-16, SR-13.18.63.3-18, SR-13.18.63.3-20, SR-13.18.63.3-21, GR-13.18.63.4-12, GR-13.18.63.4-13, GR-13.18.63.4-14, GR-13.18.63.4-15, GR-13.18.63.4-16]
*> accept: [2023]
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB505TVG.
      *> kb/Work PB505 - THE FORMAT 2 (TABLE) VALUE OVER THE WHOLE POPULATION 13.18.63.3 SR18 ADMITS.
      *> Until this landed, DataBinder.ValidateTableValues accepted exactly one shape - a single-dimension
      *> table VALUE on the entry that itself carries the OCCURS clause - and every other shape exited
      *> through ONE staged diagnostic, COBOL0899, "recognized but currently supported only on a
      *> single-dimension table's own OCCURS entry".  That refusal covered CONFORMING source: SR18 says
      *> "A data description entry that contains the VALUE clause shall contain an OCCURS clause or be
      *> subordinate to a data description entry that contains an OCCURS clause", and the subordinate half
      *> was rejected.  It also stood in for SR20 sentence 1, SR21 sentence 1, SR22's subordinate arm and
      *> SR23, none of which was written down anywhere.
      *>
      *> EXPECTED VALUES ARE DERIVED FROM THE SPEC, and were written down before the confirming run:
      *>   13.18.63.4 GR12 - "A format 2 VALUE clause initializes a table element to the value of
      *>     literal-1.  The table element initialized is identified by subscript-1.  Consecutive table
      *>     elements are initialized, in turn, to the value of successive occurrences of the literal-1.
      *>     Consecutive table elements are referenced by incrementing by 1 the subscript that represents
      *>     the least inclusive dimension of the table.  When any reference to a subscript, prior to
      *>     incrementing it, is equal to the maximum number of occurrences ... that subscript is set to 1
      *>     and the subscript for the next most inclusive dimension of the table is incremented by 1."
      *>   13.18.63.4 GR13 - under TO, "all occurrences of literal-1 are reused, in the order specified,
      *>     as a source during the initialization described in General rule 12" until subscript-2's
      *>     element is initialized.
      *>   13.18.63.4 GR14 - "If the TO phrase is not specified, it is as if the TO phrase were specified
      *>     with each subscript-2 as the maximum number of occurrences ... of the table associated with
      *>     each corresponding subscript-1."
      *>   13.18.63.4 GR15 - "If multiple specifications of the FROM phrase reference the same table
      *>     element, the value defined by the last specified FROM phrase in the VALUE clause is assigned
      *>     to the table element."
      *>   13.18.63.4 GR16a - with a TO phrase "the initial capacity is increased, if necessary, to the
      *>     value of the corresponding subscript-2, provided that this value does not lie outside the
      *>     range defined by the minimum and expected capacity specified in the OCCURS clause."
      *>   13.18.63.4 GR5 (carried into format 2 by GR11) - "the group area is initialized without
      *>     consideration for the individual elementary or group items contained within this group."
      *>   13.18.57.4 GR1 - a TYPE reference assumes the type declaration's data description; the VALUE
      *>     clause is not in its exclusion list, in either of its two formats.
      *>
      *> LINE 1  SR18's SUBORDINATE arm.  The VALUE is on S-X, the OCCURS on S-TAB.  No TO, so GR14 makes
      *>         it TO (3); two literals cyclically reused by GR13: AB, CD, AB.        -> 1[AB|CD|AB]
      *> LINE 2  TWO DIMENSIONS.  Six literals from (1 1) to (2 3) in GR12's odometer order:
      *>         (1 1)=1 (1 2)=2 (1 3)=3, carry, (2 1)=4 (2 2)=5 (2 3)=6.              -> 2[123|456]
      *> LINE 3  GR15 ACROSS DIMENSIONS.  "A" FROM (1 1) TO (2 2) keys all four elements of the 2x2;
      *>         "Z" FROM (1 2) TO (2 1) then keys (1 2) and (2 1) - the two elements between them in
      *>         odometer order - and being LATER it wins on both.                     -> 3[AZ|ZA]
      *> LINE 4  A GROUP entry's table VALUE.  13.18.63.3 SR16 carries SR13 onto format 2 and GR5
      *>         initializes the AREA, per occurrence: "ABCD" is 4 character positions over G-P (2) and
      *>         G-Q (2), for occurrence 1 and occurrence 2 alike.                     -> 4[AB/CD|AB/CD]
      *> LINE 5  A TYPE clone keeps the table VALUE (13.18.57.4 GR1).                  -> 5[AB|CD|AB]
      *> LINE 6  A DYNAMIC dimension OUTSIDE the VALUE-carrying entry.  D-TAB opens at its OCCURS FROM
      *>         minimum 1; D-X's TO (3) raises the initial capacity to 3 by GR16a (3 lies inside
      *>         [1, 4]); the three occurrences take AB, CD, AB.  D-CAP is the CAPACITY register.
      *>                                                                  -> 6[0000000003][AB|CD|AB]
      *> LINE 7  THE BIT CARRIER, the third storage lane.  The level-01 REDEFINES puts BG's members on it
      *>         (13.18.63.3 SR12 bars a VALUE in the redefinING entry, never in the redefined one).  Two
      *>         boolean literals over three occurrences: GR14's implied TO (3) and GR13's cyclic reuse.
      *>         3 x PIC 1(4) is 12 boolean positions, which 8.5.1.6.3 packs into ceil(12/8) = 2
      *>         character positions, so the alias is PIC X(2).             -> 7[1010|0101|1010]
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S-GRP.
           05 S-TAB OCCURS 3.
               10 S-X PIC X(2) VALUES ARE "AB" "CD" FROM (1).
       01 M-GRP.
           05 M-ROW OCCURS 2.
               10 M-C PIC 9 OCCURS 3 VALUES ARE 1 2 3 4 5 6 FROM (1 1) TO (2 3).
       01 W-GRP.
           05 W-ROW OCCURS 2.
               10 W-C PIC X OCCURS 2 VALUES ARE "A" FROM (1 1) TO (2 2)
                                                "Z" FROM (1 2) TO (2 1).
       01 G-REC.
           05 G-T OCCURS 2 VALUE "ABCD" FROM (1) TO (2).
               10 G-P PIC X(2).
               10 G-Q PIC X(2).
       01 TT IS TYPEDEF.
           05 T-X PIC X(2) OCCURS 3 VALUES ARE "AB" "CD" FROM (1).
       01 T-REC TYPE TT.
       01 D-GRP.
           05 D-TAB OCCURS DYNAMIC CAPACITY IN D-CAP FROM 1 TO 4.
               10 D-X PIC X(2) VALUES ARE "AB" "CD" FROM (1) TO (3).
       01 BG GROUP-USAGE BIT.
           05 BT PIC 1(4) OCCURS 3 VALUES ARE B"1010" B"0101" FROM (1).
       01 BV REDEFINES BG PIC X(2).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "1[" S-X(1) "|" S-X(2) "|" S-X(3) "]"
           DISPLAY "2[" M-C(1 1) M-C(1 2) M-C(1 3) "|"
                        M-C(2 1) M-C(2 2) M-C(2 3) "]"
           DISPLAY "3[" W-C(1 1) W-C(1 2) "|" W-C(2 1) W-C(2 2) "]"
           DISPLAY "4[" G-P(1) "/" G-Q(1) "|" G-P(2) "/" G-Q(2) "]"
           DISPLAY "5[" T-X OF T-REC (1) "|" T-X OF T-REC (2) "|"
                        T-X OF T-REC (3) "]"
           DISPLAY "6[" D-CAP "][" D-X(1) "|" D-X(2) "|" D-X(3) "]"
           DISPLAY "7[" BT(1) "|" BT(2) "|" BT(3) "]"
           GOBACK.
END PROGRAM PB505TVG.
