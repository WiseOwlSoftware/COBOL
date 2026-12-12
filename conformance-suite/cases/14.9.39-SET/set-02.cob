      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: l1_set_format1_once_and_itemid
      *> rules: [GR-14.9.39.4-2]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.39.4 GR2 (SET statement, format 1, the rule head) —
      *> "The value of the sending operand is determined once at the
      *> beginning of the execution of the statement. However, item
      *> identification of the data item referenced by identifier-1 is
      *> done immediately before the value of that data item is
      *> changed."  Both sentences are pinned, one per output line.
      *>
      *> LINE 1 (ONCE) pins the FIRST sentence.  `SET IX IY TO T(IX)+1`
      *> is a legal format 1: every receiver is an index-name-1, so
      *> §2023:14.9.39.3 SR3 (no arithmetic-expression-1 when identifier-1
      *> is of class index) and SR4 (a numeric identifier-1 requires
      *> index-name-2) cannot bite.  IX refers to occurrence 1 and
      *> T(1) = 3, so arithmetic-expression-1 evaluates to 4 — ONCE.
      *> GR2 a)1.c then sets EACH index-name to the element whose
      *> occurrence number is that expression, so IX = IY = 4; GR2 c)
      *> copies an index-name-2's occurrence number into a numeric
      *> identifier-1, so N = 4 and M = 4.
      *> DISCRIMINATOR: a per-receiver re-evaluation of the sender
      *> would read T(IX) again AFTER IX had become 4, and T(4) is
      *> seeded to 8 for exactly that reason — it would print M=9.
      *> Every value stays inside OCCURS 9, so §2023:14.9.39.4 GR2a.1.b's
      *> EC-RANGE-INDEX leg is not reached on either reading and the
      *> two readings differ only in the printed number.
      *>
      *> LINE 2 (ITEMID) pins the SECOND sentence.  `SET N T(N) TO IX`
      *> has index-name-2 as the sending operand (SR4 satisfied) and
      *> both receivers are integer data items (SR1).  IX refers to
      *> occurrence 2, so GR2 c) stores 2 into each receiver.  Item
      *> identification of the SECOND receiver, T(N), is done
      *> immediately before ITS value is changed — by which time the
      *> first receiver has already made N = 2 — so the element
      *> written is T(2).  Expected: N=2, T(1)=0, T(2)=2, T(3)=0.
      *> DISCRIMINATOR: hoisting the receivers' subscripts to the
      *> start of the statement would have written T(1) and printed
      *> T=200.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1SETG2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 T PIC 9 OCCURS 9 INDEXED BY IX IY.
       01 N PIC 9 VALUE 1.
       01 M PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN.
           MOVE 3 TO T(1)
           MOVE 8 TO T(4)
           SET IX TO 1
           SET IX IY TO T(IX) + 1
           SET N TO IX
           SET M TO IY
           DISPLAY "ONCE N=" N " M=" M
           MOVE 0 TO T(1)
           MOVE 0 TO T(2)
           MOVE 0 TO T(3)
           MOVE 1 TO N
           SET IX TO 2
           SET N T(N) TO IX
           DISPLAY "ITEMID N=" N " T=" T(1) T(2) T(3)
           GOBACK.
       END PROGRAM L1SETG2.
      *>--- test
      *> id: pb5386_set_receiver_identified_at_store
      *> rules: [GR-14.9.39.4-2]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> kb/Work PB5386. "item identification of the data item
      *> referenced by identifier-1 is done immediately before the
      *> value of that data item is changed" (ISO 14.9.39.4 GR2; 1985
      *> VI.6.23.4 GR3d). I is in a record a REDEFINES shares, the
      *> subscript form that was evaluated once before the statement
      *> ran (it set WE (1)): WE (I) is identified after I is set, so
      *> WE (2) receives the occurrence number 2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5386ST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A.
           05 I PIC 9 VALUE 1.
       01  B REDEFINES A PIC X.
       01  WT.
           05 WE PIC 9 OCCURS 3 VALUE 0.
       01  XT.
           05 XE PIC 9 OCCURS 3 INDEXED BY IX.
       PROCEDURE DIVISION.
       P1.
           SET IX TO 2.
           SET I, WE (I) TO IX.
           DISPLAY "WT[" WT "] I=" A.
           EXIT PROGRAM.
       END PROGRAM PB5386ST.
      *>--- test
      *> id: pb459_set_index_overflow_unchanged
      *> rules: [GR-14.9.39.4-4, DOC-A.1-128]
      *> accept: [85]
      *>---
      *> kb/Work PB459 - the COBOL-85 leg of the index range rule, where there IS no exception-condition
      *> mechanism: no >>TURN directive, no EC-RANGE-INDEX, no declarative to reach. What remains is the OTHER
      *> half of ISO 13.18.38.4 GR2 / 14.9.39.4 GR4 a), which is not conditional on checking at all - "the
      *> execution of the SET statement is unsuccessful, and the content of the receiving operand is
      *> unchanged". Before PB459 the augment was formed in the 64-bit carrier, so crossing the boundary was a
      *> silent WRAP to a negative occurrence number at every edition, 85 included.
      *>
      *> An 85 numeric literal is limited to 18 digits, so the boundary is approached by repeated addition
      *> rather than by one 19-digit literal, and the witness is arithmetic rather than a printed 19-digit
      *> value (an 85 PICTURE is limited to 18 digits too).
      *>
      *> EXPECTED OUTPUT, DERIVED FROM THE SPEC AND NOT FROM A RUN:
      *>
      *> IX starts at 1. Each of the ten UP BY 999999999999999999 statements is governed by GR4:
      *>   - passes 1..9 give 1 + k * 999999999999999999; after the 9th, IX = 8999999999999999992, which is
      *>     inside the implementor index range (docs/CONFORMANCE.md 7, DOC-A.1-128: the signed 64-bit
      *>     interval, maximum 9223372036854775807), so GR4 b) applies and the index moves;
      *>   - the 10th would make it 9999999999999999991, OUTSIDE that range, so GR4 a) applies: the SET is
      *>     unsuccessful and IX is unchanged at 8999999999999999992.
      *> The nine DOWN BY statements then subtract 8999999999999999991, leaving IX at exactly 1, and
      *> SET N TO IX reads that occurrence number => 1.
      *>
      *> If the tenth UP BY had wrapped instead of being refused - the pre-PB459 behaviour - IX would have
      *> become -8446744073709551625 and the nine subtractions would have driven it further away, so this one
      *> line distinguishes the two implementations exactly.
      *>
      *>   BACK-TO=   1
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB459SETIX85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC 9(2) OCCURS 5 TIMES INDEXED BY IX.
       01 N PIC 9(4).
       01  N-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
           SET IX TO 1
           PERFORM 10 TIMES
               SET IX UP BY 999999999999999999
           END-PERFORM
           PERFORM 9 TIMES
               SET IX DOWN BY 999999999999999999
           END-PERFORM
           SET N TO IX
           MOVE N TO N-E
           DISPLAY "BACK-TO=" N-E
           EXIT PROGRAM.
       END PROGRAM PB459SETIX85.
      *>--- test
      *> id: pb461_all_literal_value_roundtrip_85
      *> rules: [GR-14.9.39.4-6]
      *> accept: [85]
      *>---
      *> kb/Work PB461 - ONE reading of a level-88 VALUE operand, proved by the ROUND TRIP. ISO 14.9.39.4 GR6:
      *> "the literal in the VALUE clause associated with condition-name-1 is placed in the conditional variable
      *> according to the rules for the VALUE clause"; 8.8.4.5.3 GR3: "the result of the test is true if one of
      *> the values corresponding to condition-name-1 equals the value of its associated conditional variable".
      *> Together they make SET <cond> TO TRUE followed by IF <cond> an IDENTITY for every operand form, which is
      *> what this golden measures - every line is a SET whose own condition is then tested.
      *>
      *> The expected images are COMPUTED FROM 8.3.3.6.4 GR2, not measured: the string is "repeated character by
      *> character until the size of the resultant string is greater than or equal to the number of character
      *> positions in the associated data item", then "truncated from the right" to that count. So ALL "*" on
      *> X(4) is ****, ALL "AB" on X(4) is ABAB, and ALL "AB" on X(5) is ABABA - the odd width is the leg that
      *> tells GR2's repeat-then-truncate from a whole-copy fill. In Formats 1-5 the word ALL is OPTIONAL
      *> (8.3.3.6.2 underlines ALL only in Format 6), so ALL SPACES is the Format-2 constant and fills; GR4 gives
      *> the zero format "the numeric value '0'" on a numeric conditional variable.
      *>
      *> MEASURED BEFORE the fix: the rule was written down in three emitters and each covered a different half.
      *> AFTER-SET printed [ALL"] - the glued parse text - and the SET's own condition was FALSE; ALL SPACES
      *> stored correctly but tested FALSE; a figurative ZERO on a numeric conditional variable emitted the bare
      *> identifier ZEROL and failed the C# compilation outright.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB461-ALL-VALUE-85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(4) VALUE "ZZZZ".
          88 A-STAR VALUE ALL "*".
       01 WS-B PIC X(4) VALUE "ZZZZ".
          88 B-AB VALUE ALL "AB".
       01 WS-C PIC X(5) VALUE "ZZZZZ".
          88 C-AB VALUE ALL "AB".
       01 WS-D PIC X(4) VALUE "ZZZZ".
          88 D-SP VALUE ALL SPACES.
       01 WS-E PIC X(4) VALUE "ZZZZ".
          88 E-QU VALUE ALL QUOTES.
       01 WS-F PIC 9(4) VALUE 1234.
          88 F-ZE VALUE ZERO.
       01 WS-G PIC 9(4) VALUE 1234.
          88 G-ZE VALUE ALL ZEROS.
       01 WS-H.
          88 H-STAR VALUE ALL "*".
          05 H-1 PIC X(2) VALUE "ZZ".
          05 H-2 PIC X(2) VALUE "ZZ".
       01  WS-F-E PIC ZZZ9.
       01  WS-G-E PIC ZZZ9.
       PROCEDURE DIVISION.
       PB4305-LEAD.
           SET A-STAR TO TRUE
           DISPLAY "A=[" WS-A "]"
           IF A-STAR DISPLAY "A-TRUE" ELSE DISPLAY "A-FALSE" END-IF
           SET B-AB TO TRUE
           DISPLAY "B=[" WS-B "]"
           IF B-AB DISPLAY "B-TRUE" ELSE DISPLAY "B-FALSE" END-IF
           SET C-AB TO TRUE
           DISPLAY "C=[" WS-C "]"
           IF C-AB DISPLAY "C-TRUE" ELSE DISPLAY "C-FALSE" END-IF
           SET D-SP TO TRUE
           DISPLAY "D=[" WS-D "]"
           IF D-SP DISPLAY "D-TRUE" ELSE DISPLAY "D-FALSE" END-IF
           SET E-QU TO TRUE
           DISPLAY "E=[" WS-E "]"
           IF E-QU DISPLAY "E-TRUE" ELSE DISPLAY "E-FALSE" END-IF
           SET F-ZE TO TRUE
           MOVE WS-F TO WS-F-E
           DISPLAY "F=[" WS-F-E "]"
           IF F-ZE DISPLAY "F-TRUE" ELSE DISPLAY "F-FALSE" END-IF
           SET G-ZE TO TRUE
           MOVE WS-G TO WS-G-E
           DISPLAY "G=[" WS-G-E "]"
           IF G-ZE DISPLAY "G-TRUE" ELSE DISPLAY "G-FALSE" END-IF
           SET H-STAR TO TRUE
           DISPLAY "H=[" WS-H "]"
           IF H-STAR DISPLAY "H-TRUE" ELSE DISPLAY "H-FALSE" END-IF
           EXIT PROGRAM.
       END PROGRAM PB461-ALL-VALUE-85.
      *>--- test
      *> id: pb450_set_outer_repetition
      *> rules: [GR-14.9.39.4-8, FMT-14.9.39.2]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> !! THE PRINTED OUTER REPETITION, ON BOTH FORMATS THAT PRINT IT. kb/Work PB450.
      *>
      *> ISO 14.9.39.2 gives Format 3 (switch-setting) and Format 4 (condition-setting) the SAME printed
      *> skeleton: an inner brace `{ name } ...` and an OUTER brace around the whole
      *> `{ name } ... TO { keyword | keyword }` unit, with a trailing `...` on the outer brace. The figure
      *> notes say so in words for both:
      *>   Format 3 - "The whole `{ mnemonic-name-1 } ... TO { ON | OFF }` phrase is itself wrapped in an
      *>               outer brace pair whose trailing `...` repeats it, so several switch-setting phrases
      *>               may follow one SET."
      *>   Format 4 - "The outer braces enclose the single repeated unit; the trailing `...` repeats the
      *>               whole braced portion, so several `condition-name ... TO TRUE|FALSE` groups may be
      *>               written in one SET statement. The inner `...` after `{ condition-name-1 }` repeats
      *>               the condition-name itself."
      *> (Both read off the RENDERED page - PDF p760 / folio 730 - not the OCR, because the ellipsis
      *> placement is a diagram fact. CLAUDE.md rule 1.)
      *> The grammar carried Format 3's outer `...` and had DROPPED Format 4's, so the Format-4 legs below
      *> were `error COBOL0001: unexpected 'TO'` on conforming source while their Format-3 twins compiled.
      *>
      *> Expected values, COMPUTED FROM THE STANDARD (not measured):
      *>   14.9.39.4 GR8 - "If multiple condition-names are specified, the results are the same as if a
      *>   separate SET statement had been written for each condition-name-1" - so the two-group Format-4
      *>   statement is exactly the two single-group statements, in written order, and GR6 places each
      *>   condition-name's FIRST VALUE literal (13.18.63.4 GR20) in its own conditional variable:
      *>     SET F-YES TO TRUE G-HIGH TO TRUE  -> WS-F = "Y" and WS-G = 9
      *>   The inner `...` is exercised on the same statement's first group (two condition-names of ONE
      *>   conditional variable would be a different fact, so the second group's `H-ONE H-TWO` share theirs:
      *>   both name WS-H, the LAST store wins in written order -> WS-H = 2).
      *>   14.9.39.4 GR4/GR5 - a Format-3 group sets its switches to the status its own ON/OFF names, so
      *>     SET SW-A TO ON SW-B TO OFF -> 12.3.7's switch-status conditions answer A-ON and B-OFF.
      *>
      *> COBOL-2002 is the earliest edition of the Format-4 repetition (kb/Work PB4919): COBOL-85 prints
      *> Format 4 as SET {condition-name-1} ... TO TRUE with no outer ellipsis (§1985:VI.6.23.2), and the
      *> 2002 text adds it (constructs.json set-condition-repeated-2002; its 85 refusal is
      *> pb4919-set-condition-repeated-at-85). The FALSE arm is a separate COBOL-2002 addition -
      *> set-condition-false-2002 - which is why this program writes TRUE only and its mixed twin is
      *> pb450_set_condition_mixed_groups.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB450OUTREP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SWITCH-1 IS SW-A ON STATUS IS A-ON OFF STATUS IS A-OFF
           SWITCH-2 IS SW-B ON STATUS IS B-ON OFF STATUS IS B-OFF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-F PIC X VALUE "N".
          88 F-YES VALUE "Y".
       01 WS-G PIC 9 VALUE 0.
          88 G-HIGH VALUE 9.
       01 WS-H PIC 9 VALUE 0.
          88 H-ONE VALUE 1.
          88 H-TWO VALUE 2.
       PROCEDURE DIVISION.
       MAIN-P.
           SET F-YES TO TRUE G-HIGH TO TRUE
           DISPLAY "F=" WS-F " G=" WS-G
           SET H-ONE H-TWO TO TRUE
           DISPLAY "H=" WS-H
           SET SW-A TO ON SW-B TO OFF
           IF A-ON DISPLAY "A=ON" ELSE DISPLAY "A=OFF" END-IF
           IF B-OFF DISPLAY "B=OFF" ELSE DISPLAY "B=ON" END-IF
           SET SW-A TO OFF SW-B TO ON
           IF A-OFF DISPLAY "A2=OFF" ELSE DISPLAY "A2=ON" END-IF
           IF B-ON DISPLAY "B2=ON" ELSE DISPLAY "B2=OFF" END-IF
           DISPLAY "DONE"
           GOBACK.
       END PROGRAM PB450OUTREP.
      *>--- test
      *> id: l1-set-sr12c2-self-narrowing
      *> rules: [SR-14.9.39.3-12]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.39.3 SR12c.2. — with the predefined object
      *> reference SELF as identifier-4 and an object-class-name
      *> receiver, "the class containing the SET statement shall be
      *> the same class or a subclass of the class specified in the
      *> description of the data item referenced by identifier-3".
      *> `SET R TO SELF` here sits in an instance method of L1C2NB
      *> while R is described OBJECT REFERENCE L1C2ND, and L1C2ND
      *> INHERITS FROM L1C2NB.  The class containing the SET is
      *> therefore the SUPERCLASS of identifier-3's class — neither
      *> the same class nor a subclass of it — so c)2. is violated.
      *> R carries no ONLY phrase (c)1. satisfied) and no FACTORY
      *> phrase, and the SET is in the INSTANCE definition (c)3.
      *> satisfied), so c)2. is the only rule left to fail and the
      *> rejection cannot be attributed to a sibling.
      *> This is the rejecting twin of
      *> 2002/l1_set_sr12c2_self_conformance, whose SUBCLASS leg is
      *> the same shape with the inheritance direction reversed and
      *> which must COMPILE AND RUN.
      *> Reject-at names 2002 onward because class definitions and
      *> object-reference data items are COBOL-2002 constructs; the
      *> rule itself carries no edition condition.
      *> WHY THE .err ASSERTS THE RULE TAG AND NOT THE BARE CODE.
      *> COBOL0867 is emitted from seven distinct sites in the
      *> object-reference SET binder, so a bare code cannot say
      *> WHICH of the format-5 obligations rejected the program --
      *> a shipped negative already asserts that bare code for
      *> SR10d2.  The .err holds `SR12c2`, a contiguous substring
      *> of the c)2. arm's own message.
      *> RUN-TIME WATCH FOR THE DIRECTOR: the c)2. arm fires only
      *> once the receiver's object-class-name RESOLVES in the
      *> class table.  L1C2ND is named in L1C2NB's REPOSITORY -- a
      *> class naming its own SUBCLASS -- and if that failed to
      *> resolve the binder would fall through to the interface arm
      *> and emit NOTHING.  That shows up as the "must be
      *> REJECTED" assertion failing, not as a false green.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1SETC2N.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS L1C2NB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE L1C2NB.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE L1C2NB "NEW" RETURNING O.
           INVOKE O "GRAB".
           STOP RUN.
       END PROGRAM L1SETC2N.

       IDENTIFICATION DIVISION.
       CLASS-ID. L1C2NB INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS L1C2ND.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R USAGE OBJECT REFERENCE L1C2ND.
       PROCEDURE DIVISION.
       METHOD-ID. GRAB.
       PROCEDURE DIVISION.
       MAIN.
           SET R TO SELF.
       END METHOD GRAB.
       END OBJECT.
       END CLASS L1C2NB.

       IDENTIFICATION DIVISION.
       CLASS-ID. L1C2ND INHERITS FROM L1C2NB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS L1C2NB.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "PING".
       END METHOD PING.
       END OBJECT.
       END CLASS L1C2ND.
      *>--- test
      *> id: l1_set_sr12a2_class_conformance
      *> rules: [SR-14.9.39.3-12]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.39.3 SR12a.2. — SET format 5 (object-reference
      *> assignment) where identifier-3 is described with an
      *> object-class-name and WITHOUT an ONLY phrase: "the
      *> object-class-name specified in the description of the data
      *> item referenced by identifier-4 shall reference the same
      *> class or a subclass of the class specified in the description
      *> of the data item referenced by identifier-3".
      *> Neither receiver below carries ONLY, so the rule's own guard
      *> holds and a)2. — not a)1. — governs; neither side carries
      *> FACTORY, so a)3. is satisfied by both being absent.
      *>
      *> BOTH ADMITTED LEGS ARE EXERCISED, and the two DISPLAY lines
      *> are what separates them:
      *>   SET B TO D  — the SUBCLASS leg.  D is described
      *>     OBJECT REFERENCE L1A2D and L1A2D INHERITS FROM L1A2B, so
      *>     identifier-4's class is a subclass of identifier-3's.
      *>   SET B TO B2 — the SAME-CLASS leg.  Both are described
      *>     OBJECT REFERENCE L1A2B.
      *>
      *> EXPECTED OUTPUT, DERIVED FROM THE RULE TEXT AND ITS
      *> NEIGHBOURS, NOT FROM A RUN.  §2023:14.9.39.4 GR9: "If
      *> identifier-4 is specified, a reference to the object
      *> identified by identifier-4 is placed into each data item
      *> referenced by identifier-3" — so after `SET B TO D` the
      *> reference held in B identifies the L1A2D instance, and after
      *> `SET B TO B2` it identifies an L1A2B instance.  §2023:14.9.23.4
      *> GR2: "Identifier-1 identifies an instance object … literal-1
      *> … identifies a method OF THAT OBJECT that will act upon that
      *> instance object" — the method is resolved on the object, not
      *> on the receiver's DECLARED class.  Hence DERIVED then BASE.
      *> DISCRIMINATOR: a widening that copied only the base part of
      *> the object, or that resolved SPEAK statically on B's declared
      *> class L1A2B, would print BASE twice.
      *>
      *> The REJECTING twin is negative/l1-set-sr12a2-superclass-sender
      *> (the narrowing direction, which a)2. forbids); the two differ
      *> only in which operand is the subclass, which is what makes
      *> the pair a test of the RULE rather than of the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1SETA2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS L1A2B
           CLASS L1A2D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B USAGE OBJECT REFERENCE L1A2B.
       01 B2 USAGE OBJECT REFERENCE L1A2B.
       01 D USAGE OBJECT REFERENCE L1A2D.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE L1A2D "NEW" RETURNING D.
           SET B TO D.
           INVOKE B "SPEAK".
           INVOKE L1A2B "NEW" RETURNING B2.
           SET B TO B2.
           INVOKE B "SPEAK".
           GOBACK.
       END PROGRAM L1SETA2.

       IDENTIFICATION DIVISION.
       CLASS-ID. L1A2B INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "BASE".
       END METHOD SPEAK.
       END OBJECT.
       END CLASS L1A2B.

       IDENTIFICATION DIVISION.
       CLASS-ID. L1A2D INHERITS FROM L1A2B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS L1A2B.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK OVERRIDE.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "DERIVED".
       END METHOD SPEAK.
       END OBJECT.
       END CLASS L1A2D.
      *>--- test
      *> id: pb153-set-address-strong-to-unrestricted
      *> rules: [SR-14.9.39.3-19]
      *> portable: unverified
      *>---
      *> ISO 14.9.39.3 SR19, second sentence - THE RECEIVER ARM of
      *> SET Format 7: "If data-name-1 is a strongly-typed group item
      *> or a restricted pointer, identifier-6 shall reference a
      *> data-pointer restricted to the type of data-name-1."
      *> 'SET ADDRESS OF based TO ptr' and 'SET ptr TO ADDRESS OF x'
      *> are SEPARATE code paths in PtrBinder; its sibling fixture
      *> pb153-set-unrestricted-to-address-of-strong covers the other,
      *> because a sweep that fixes one arm of a two-arm dispatch is
      *> this repo's most reproducible defect shape.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB153N3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TPT TYPEDEF STRONG.
          05 F PIC 9(4).
       01 V TYPE TPT BASED.
       01 Q USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN.
           SET ADDRESS OF V TO Q.
           STOP RUN.
      *>--- test
      *> id: pb153-set-unrestricted-to-address-of-strong
      *> rules: [SR-14.9.39.3-19]
      *> portable: unverified
      *>---
      *> ISO 14.9.39.3 SR19, THIRD SENTENCE - THE SENDER ARM.
      *> (It is an UNNUMBERED continuation paragraph of rule 19),
      *> NOT SR20: rendered folio 736 / PDF p766, 20) is FORMAT 8's
      *> function-pointer rule. This comment said SR20 - kb/Work
      *> PB450 corrected it.)
      *> "If identifier-6
      *> references a restricted data-pointer, either identifier-5
      *> shall reference a data-pointer restricted to the same type or
      *> data-name-1 shall be a typed item of the type to which
      *> identifier-6 is restricted."
      *> ADDRESS OF a strongly-typed group IS a restricted
      *> data-pointer - 8.4.3.11.4 GR2, and Annex D.9.2.2 item 2 lists
      *> it as one of the model's TWO sources. THIS ARM NEEDS NO
      *> GRAMMAR AT ALL and was violable from the day strong TYPEDEF
      *> landed. kb/Work PB153.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB153N4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TPT TYPEDEF STRONG.
          05 F PIC 9(4).
       01 V TYPE TPT.
       01 Q USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN.
           SET Q TO ADDRESS OF V.
           STOP RUN.
      *>--- test
      *> id: pb155-set-to-edited
      *> rules: [SR-14.9.39.3-2]
      *> portable: unverified
      *>---
      *> ISO 8.8.1.1 via 13.18.38.3 r7's index-name window: the window
      *> admits an INDEX-NAME beside the ordinary numeric operands - it
      *> does not suspend the class screen. R29 moved SET / PERFORM
      *> VARYING / compound subscripts and relation operands to the
      *> window context and the 8.8.1.1 screen was never widened to it,
      *> so SET IX TO <alphanumeric-edited> silently digit-decoded
      *> under STRICT while ADD drew 0844 (kb/Work PB155's sweep).
      *> kb/Work PB212: the refusal is now 14.9.39.3 SR2's own - XE is
      *> neither identifier-2 (class index) nor numeric (COBOL2326).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB155N9.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 XE PIC XXBXX VALUE "AB CD".
       01 T.
          05 E OCCURS 3 INDEXED BY IX PIC X.
       PROCEDURE DIVISION.
       MAIN.
           SET IX TO XE
           STOP RUN.
      *>--- test
      *> id: pb4107-set-group-member-pointers-naming-each-other
      *> rules: [SR-14.9.39.3-22]
      *> portable: unverified
      *>---
      *> kb/Work PB4107 (branch review R1-1) - "the same signature" of
      *> two prototypes whose formals are strongly-typed groups is
      *> decided by 9.3.8.2.3 rule 7's equivalent type declarations,
      *> 8.5.3.1 (cite.py --check 8.5.3.1 -> OK 8.5.3.1): "Two type
      *> declarations are considered equivalent when they have the same
      *> type-name", with corresponding elementary items of the same
      *> USAGE clauses, whose TO phrase is compared by the prototype it
      *> names (docs/CONFORMANCE.md D-RP1).
      *> GS1 takes a strong group TG holding a pointer TO GS2, GS2 one
      *> holding a pointer TO GS1: the two TG differ in that USAGE
      *> clause, so GS1 and GS2 have two signatures, and SET B TO A (B
      *> restricted to GS2, A to GS1) is refused by 14.9.39.3 SR22 (OK
      *> 14.9.39.3 22)) "the program-prototypes associated with
      *> identifier-7 and identifier-8 shall have the same signature"
      *> (COBOL1959). Strong groups naming ONE prototype have one
      *> signature: _unassigned/pb3120_group_formal_pointer_type.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GS1 IS PROTOTYPE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM GS2.
       DATA DIVISION.
       LINKAGE SECTION.
       01 PT IS TYPEDEF USAGE PROGRAM-POINTER TO GS2.
       01 TG IS TYPEDEF STRONG.
          05 L-P TYPE PT.
       01 L-G TYPE TG.
       PROCEDURE DIVISION USING L-G.
       END PROGRAM GS1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GS2 IS PROTOTYPE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM GS1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 PT IS TYPEDEF USAGE PROGRAM-POINTER TO GS1.
       01 TG IS TYPEDEF STRONG.
          05 L-P TYPE PT.
       01 L-G TYPE TG.
       PROCEDURE DIVISION USING L-G.
       END PROGRAM GS2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4107S.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM GS1
           PROGRAM GS2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PA IS TYPEDEF USAGE PROGRAM-POINTER TO GS1.
       01 PB IS TYPEDEF USAGE PROGRAM-POINTER TO GS2.
       01 A TYPE PA.
       01 B TYPE PB.
       PROCEDURE DIVISION.
       MAIN-P.
           SET A TO NULL
           SET B TO A
           STOP RUN.
       END PROGRAM PB4107S.
      *>--- test
      *> id: pb4954-set-no-format-list-omits-later-formats-at-2002
      *> rules: [SR-14.9.39.3-23]
      *> portable: unverified
      *>---
      *> kb/Work PB4954. At --std 2002 the SET UP/DOWN BY formats are
      *> Format 2 (index-arithmetic) and Format 9 (data-pointer-arithmetic,
      *> Format 10 of the 2023 numbering), both printed by §2002:14.8.35.1
      *> (checked with cite.py --check). The dynamic-capacity-table format
      *> (2023 Format 14) is a 2014 feature. WS-N is an integer data item,
      *> so no format admits it, and the refusal's list names Format 10 and
      *> Format 2 but not Format 14.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4954A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9(4) VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET WS-N UP BY 1
           STOP RUN.
