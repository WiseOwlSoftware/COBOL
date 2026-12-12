      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb4238-qualified-reference-bare-headers
      *> rules: [FMT-8.4.2.2.2]
      *> accept: [85]
      *>---
      *> kb/Work PB4238. ISO 14.4.1: "It consists of a paragraph-name (that may be
      *> qualified) or a section-name" (cite.py --check 14.4.1 -> OK): the QUALIFIED
      *> form belongs to the procedure-name that REFERS to a paragraph, and the
      *> general formats of 14.2.1 print the headers bare (section-name-1 SECTION.,
      *> paragraph-name-1.). Paragraph P1 is written in both sections, which 8.4.2.2.1
      *> allows because every reference qualifies it, so PERFORM P1 OF S1 runs the
      *> paragraph of S1 and PERFORM P1 IN S2 the one of S2 (OF and IN are the same
      *> qualifier). Each leg can fail: a compiler that resolves a header's glued text
      *> (P1OFS1) or that merges the two P1 declarations prints the wrong line, twice
      *> the same line, or refuses the program as ambiguous.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4238OK.
       PROCEDURE DIVISION.
       MAIN-S SECTION.
       MAIN-P.
           PERFORM P1 OF S1.
           PERFORM P1 IN S2.
           PERFORM P1 OF S1.
           EXIT PROGRAM.
       S1 SECTION.
       P1.
           DISPLAY "S1-P1".
       S2 SECTION.
       P1.
           DISPLAY "S2-P1".
       END PROGRAM PB4238OK.
      *>--- test
      *> id: pb3347_inherited_switch_condition_name_yields
      *> rules: [SR-8.4.2.2.1-1]
      *> accept: [85, 2002, 2014, 2023]
      *> main: yes
      *>---
      *> kb/Work PB3347. 8.4.6.1: "each source element may use identical user-defined words to name items independent
      *> of the use of these user-defined words by other source elements", and a reference to a name a CONTAINING
      *> element's configuration section declares is "to the item which that source element describes ... rather
      *> than to the item, possessing the same name, described in another source element". The outer program's
      *> SPECIAL-NAMES declares the switch condition-name S-ON; the contained program describes a level-88 of that
      *> spelling and its unqualified `IF S-ON` is the level-88 - the pair is NOT non-unique (they belong to
      *> different source elements), unlike the same-element pair of pb3347_switch_condition_name_beside_level88.
      *>   cite.py --check 8.4.6.1 "rather than to the item, possessing the same name, described in another source
      *>     element" -> OK
      *> V = 1 makes the contained level-88 true -> INNER-ON; SWITCH-31 is OFF (not set externally), so a binding to
      *> the switch's ON status would print INNER-OFF. A leg fails if the contained reference reads the switch or is
      *> diagnosed as ambiguous.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3347OUTER.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SWITCH-31 ON STATUS IS S-ON.
       PROCEDURE DIVISION.
       MAIN.
           CALL "PB3347INNER".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3347INNER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V PIC 9 VALUE 1.
          88 S-ON VALUE 1.
       PROCEDURE DIVISION.
       MAIN.
           IF S-ON DISPLAY "INNER-ON" ELSE DISPLAY "INNER-OFF".
           EXIT PROGRAM.
       END PROGRAM PB3347INNER.
       END PROGRAM PB3347OUTER.
      *>--- test
      *> id: pb5301-constant-and-data-name-bare-reference
      *> rules: [SR-8.4.2.2.1-1]
      *> portable: unverified
      *>---
      *> kb/Work PB5301 - §2023:8.4.2.2.1 (cite.py --check OK): "Qualification of a
      *> user-defined name is required unless one of the following is true: 1) No
      *> other name has the identical spelling." The constant KK and the data
      *> item KK share a spelling (allowed by §2023:8.3.2.2 exception 3,
      *> §2002:8.3.1.1.1), a constant-name cannot be qualified, and DISPLAY
      *> accepts an identifier or a literal, so the bare KK does not uniquely
      *> identify its item: §2023:8.4.2.2.3 SR1, COBOL1639, at 2002, 2014 and
      *> 2023 (constants exist from 2002). The program used to display the
      *> constant's 5. The declarations alone are legal
      *> (pb5301_constant_and_data_name_one_spelling).
      *> Fails if: the program compiles.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5301BR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  KK CONSTANT GLOBAL AS 5.
       01  KK PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       P1.
           DISPLAY KK.
           STOP RUN.
      *>--- test
      *> id: pb5301-global-constant-and-data-same-container
      *> rules: [SR-8.4.2.2.1-1]
      *> portable: unverified
      *>---
      *> kb/Work PB5301, review R1-1 of the w20262006b finisher: the refusal
      *> that bounds pb5301_global_constant_nearer_than_farther_global_data.
      *> The container PB5301SMID declares BOTH a GLOBAL constant KK and a
      *> GLOBAL data item KK, so in the contained PB5301SINNER the two are
      *> declared in one source element and neither is nearer (§2023:8.4.6.2.1
      *> GR3b.1 selects the source element, not an item inside it). A
      *> constant-name cannot be qualified, so the bare KK does not uniquely
      *> identify its item: §2023:8.4.2.2.3 SR1, COBOL1639.
      *> Fails if: the program compiles.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5301SOUTER.
       PROCEDURE DIVISION.
       P1.
           CALL "PB5301SMID".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5301SMID.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  KK CONSTANT IS GLOBAL AS 5.
       01  G GLOBAL.
           05  KK PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       P2.
           CALL "PB5301SINNER".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5301SINNER.
       PROCEDURE DIVISION.
       P3.
           DISPLAY KK.
           EXIT PROGRAM.
       END PROGRAM PB5301SINNER.
       END PROGRAM PB5301SMID.
       END PROGRAM PB5301SOUTER.
      *>--- test
      *> id: pb5301_constant_and_data_name_one_spelling
      *> rules: [SR-8.4.2.2.1-1]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5301 - the legal side. §2023:8.3.2.2 exception 3 (cite.py --check
      *> OK; §2002:8.3.1.1.1 is the same text): "the same name may be used as any of
      *> the following types of user-defined words: constant-name, data-name,
      *> property-name, record-key-name, record-name", so the constant KK and the
      *> data item KK of G may share a spelling. A constant-name takes no
      *> qualifier, so KK OF G names the data item and only it: §2023:8.4.2.2.1
      *> establishes uniqueness "through qualification", and a program that
      *> never writes the bare KK is legal.
      *> DERIVATION: KK OF G is the data item, whose value is 1, not the
      *> constant 5 (the bare KK would be ambiguous, see
      *> pb5301-constant-and-data-name-bare-reference).
      *> Fails if: the declarations are refused, or KK OF G reads the constant.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5301OK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  KK CONSTANT AS 5.
       01  G.
           05  KK PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       P1.
           DISPLAY KK OF G.
           GOBACK.
       END PROGRAM PB5301OK.
      *>--- test
      *> id: pb5301_constant_nearer_than_container_global_data
      *> rules: [SR-8.4.2.2.1-1]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5301, review R1-1. §2023:8.4.6.2.1 GR3a (the nearest
      *> declaring source element): the contained program INNERP declares the
      *> constant KK itself, so its reference to KK is to the item INNERP
      *> describes; the container's GLOBAL data item KK is declared farther out
      *> and does not make the name non-unique.
      *> DERIVATION: DISPLAY KK in INNERP shows the constant 5, not OUTERP's 1.
      *> Fails if: the reference is refused as ambiguous, or reads the data item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5301OUTER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  KK PIC 9 VALUE 1 GLOBAL.
       PROCEDURE DIVISION.
       P1.
           CALL "PB5301INNER".
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5301INNER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  KK CONSTANT AS 5.
       PROCEDURE DIVISION.
       P2.
           DISPLAY KK.
           EXIT PROGRAM.
       END PROGRAM PB5301INNER.
       END PROGRAM PB5301OUTER.
      *>--- test
      *> id: pb5301_global_constant_nearer_than_farther_global_data
      *> rules: [SR-8.4.2.2.1-1]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5301, review R1-1 of the w20262006b finisher: the INHERITED
      *> arm of pb5301_constant_nearer_than_container_global_data.
      *> §2023:8.4.6.2.1 GR3b.1 (cite.py --check OK): "The item in source
      *> element A if the name is declared in source element A." INNERP
      *> declares no KK; its direct container MIDP declares the GLOBAL constant
      *> KK, and MIDP's container OUTERP the GLOBAL data item KK, farther out.
      *> The nearer declaration, the constant, is the referenced item, and the
      *> data item does not make the name non-unique.
      *> DERIVATION: DISPLAY KK in INNERP shows the constant 5, not OUTERP's 1.
      *> Fails if: the reference is refused as ambiguous, or reads the data item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5301GOUTER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  KK PIC 9 VALUE 1 GLOBAL.
       PROCEDURE DIVISION.
       P1.
           CALL "PB5301GMID".
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5301GMID.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  KK CONSTANT IS GLOBAL AS 5.
       PROCEDURE DIVISION.
       P2.
           CALL "PB5301GINNER".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5301GINNER.
       PROCEDURE DIVISION.
       P3.
           DISPLAY KK.
           EXIT PROGRAM.
       END PROGRAM PB5301GINNER.
       END PROGRAM PB5301GMID.
       END PROGRAM PB5301GOUTER.
      *>--- test
      *> id: pb3347-container-switch-condition-name-beside-global-level88
      *> rules: [SR-8.4.2.2.1-1, SR-8.4.2.2.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB3347 (review round 1, R1-1). The outer program's SPECIAL-NAMES declares the switch condition-name S-ON
      *> and its data division a GLOBAL level-88 S-ON: both belong to the SAME source element, so the name is not unique
      *> there (8.4.2.2.1 1: "No other name has the identical spelling") and the contained program, which describes
      *> neither, reaches that same pair (8.4.6.2.1 3 b 2: "The item in the containing source element if the name is not
      *> declared in source element A and is declared in the source element containing source element A"). Its
      *> unqualified `IF S-ON` establishes no uniqueness (a switch condition-name takes no qualifier, 8.8.4.6.2) and is
      *> refused (COBOL1639) exactly as the same reference inside the outer program is; it used to bind the level-88
      *> silently and print READ-88 with the switch OFF. Refused at every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3347OUTERG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SWITCH-31 ON STATUS IS S-ON.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V PIC 9 VALUE 1 GLOBAL.
          88 S-ON VALUE 1.
       PROCEDURE DIVISION.
       MAIN.
           CALL "PB3347INNERG".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3347INNERG.
       PROCEDURE DIVISION.
       MAIN.
           IF S-ON DISPLAY "READ-88" ELSE DISPLAY "READ-SWITCH-OFF".
           EXIT PROGRAM.
       END PROGRAM PB3347INNERG.
       END PROGRAM PB3347OUTERG.
      *>--- test
      *> id: pb3347-switch-condition-name-ambiguous-if
      *> rules: [SR-8.4.2.2.1-1, SR-8.4.2.2.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB3347. SPECIAL-NAMES declares the switch condition-name S-ON and the same source element's data
      *> division declares a level-88 S-ON: one type of user-defined word (8.3.2.2.4), declared twice, so the name is
      *> not unique and 8.4.2.2.1 requires qualification ("1) No other name has the identical spelling"); 8.4.2.2.3
      *> SR1 requires "uniqueness shall be established through a sequence of qualifiers that precludes any ambiguity
      *> of reference" for every non unique name explicitly referenced. The unqualified `IF S-ON` establishes none -
      *> a switch condition-name takes no qualifier, so no spelling of the reference reaches the switch - and must be
      *> refused (COBOL1639); it used to bind the level-88 silently and print ON for an OFF switch. Refused at every
      *> edition: the qualification rules are not edition-dependent.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3347NEGIF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SWITCH-31 ON STATUS IS S-ON.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V PIC 9 VALUE 2.
          88 S-ON VALUE 1.
       PROCEDURE DIVISION.
       MAIN.
           IF S-ON DISPLAY "ON" ELSE DISPLAY "OFF".
           STOP RUN.
      *>--- test
      *> id: pb3347-switch-condition-name-ambiguous-set
      *> rules: [SR-8.4.2.2.1-1, SR-8.4.2.2.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB3347, the SET Format 4 position of pb3347-switch-condition-name-ambiguous-if: `SET S-ON TO TRUE`
      *> names condition-name-1, and S-ON is both the level-88 below and this element's switch condition-name, so
      *> the unqualified reference is non-unique (8.4.2.2.1 1; 8.4.2.2.3 SR1) and is refused (COBOL1639) at every
      *> edition. Before the fix it set the level-88 and said nothing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3347NEGSET.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SWITCH-31 ON STATUS IS S-ON.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V PIC 9 VALUE 2.
          88 S-ON VALUE 1.
       PROCEDURE DIVISION.
       MAIN.
           SET S-ON TO TRUE.
           STOP RUN.
      *>--- test
      *> id: pb919-index-name-ambiguous
      *> rules: [SR-8.4.2.2.1-1, SR-8.4.2.2.3-1]
      *> portable: unverified
      *>---
      *> ISO/IEC 1989:2023 §2023:8.4.2.2.3 SR1: "For each non unique user-defined name that is explicitly referenced,
      *> uniqueness shall be established through a sequence of qualifiers that precludes any ambiguity of
      *> reference." TA and TB each declare INDEXED BY IX; the bare SET IX names neither uniquely, so it is
      *> refused (COBOL1639) - SR6's IX OF EA / IX OF EB is the conforming spelling (the positive companion
      *> 85/pb919_index_name_qualified). Before kb/Work PB919 this compiled clean and both tables silently
      *> shared one index.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W57PB919N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TA.
          05 EA PIC 9(2) OCCURS 3 INDEXED BY IX.
       01 TB.
          05 EB PIC 9(2) OCCURS 4 INDEXED BY IX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET IX TO 1
           DISPLAY EA (1) EB (1)
           STOP RUN.
      *>--- test
      *> id: pb919_index_name_qualified
      *> rules: [SR-8.4.2.2.1-1, SR-8.4.2.2.3-1, SR-8.4.2.2.3-3, SR-8.4.2.2.3-6, FMT-8.4.2.2.2]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> A qualified index-name is a COBOL-2002 relaxation (2002 Annex F.2 item 108, kb/Work PB4305), so the
      *> test runs from 2002.
      *> ISO/IEC 1989:2023 §2023:8.4.2.2.3 SR1 and SR6 for INDEX-NAMES (kb/Work PB919).
      *>   SR1: "For each non unique user-defined name that is explicitly referenced, uniqueness shall be
      *>   established through a sequence of qualifiers that precludes any ambiguity of reference."
      *>   SR6: "The qualification of an index-name may include the name of the table with which the
      *>   index-name is associated, as well as any name by which that table may be qualified."
      *>   SR3: "The words IN and OF are equivalent."
      *> TA and TB each declare INDEXED BY IX, so every IX below is qualified - through its table (IX OF EA),
      *> through the table's record (IX OF TA), or with IN. Each declaration owns its OWN index (§2023:14.9.39.4
      *> GR1 associates an index-name with the table whose INDEXED BY phrase names it), so setting one never
      *> moves the other. Before PB919 the two shared ONE cell, the qualified spellings were "not defined",
      *> and the bare IX compiled clean (the negative companion pb919-index-name-ambiguous).
      *> WHY EACH LINE CAN FAIL:
      *>   EA=      the first PERFORM stores each occurrence number into EA: 01 02 03.
      *>   EB=      the second stores W * 10 into EB: 10 20 30 40 - a shared cell would leave IX at 4
      *>            (one past TA's bound) before the loop and write nothing.
      *>   PICK=    SET IX OF EA TO 2, IX OF EB TO 4, JX TO 1 (JX is unique - no qualifier needed):
      *>            EA(2)=02, EB(4)=40, EB(1)=10. One cell would read EA(4) or EB(2).
      *>   DISTINCT the relation IX OF EA = 2 AND IX IN TB = 4 is true only with two cells.
      *>   FOUND=   SEARCH EB VARYING IX OF EB from 1 stops at EB(3)=30.
      *>   UP=      SET IX OF TA UP BY 1 moves EA's index 2 -> 3: EA(3)=03; EB's index stays 3 (FOUND).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W57PB919.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TA.
          05 EA PIC 9(2) OCCURS 3 INDEXED BY IX.
       01 TB.
          05 EB PIC 9(2) OCCURS 4 INDEXED BY IX JX.
       01 W  PIC 9(2).
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM VARYING IX OF TA FROM 1 BY 1 UNTIL IX OF TA > 3
               SET EA (IX OF EA) TO IX OF EA
           END-PERFORM
           PERFORM VARYING IX IN TB FROM 1 BY 1 UNTIL IX IN TB > 4
               SET W TO IX OF EB
               COMPUTE EB (IX OF EB) = W * 10
           END-PERFORM
           DISPLAY "EA=" EA (1) " " EA (2) " " EA (3)
           DISPLAY "EB=" EB (1) " " EB (2) " " EB (3) " " EB (4)
           SET IX OF EA TO 2
           SET IX OF EB TO 4
           SET JX TO 1
           DISPLAY "PICK=" EA (IX OF EA) " " EB (IX OF EB) " " EB (JX)
           IF IX OF EA = 2 AND IX IN TB = 4
               DISPLAY "DISTINCT"
           END-IF
           SET IX OF EB TO 1
           SEARCH EB VARYING IX OF EB
               AT END DISPLAY "NONE"
               WHEN EB (IX OF EB) = 30 DISPLAY "FOUND=" EB (IX OF EB)
           END-SEARCH
           SET IX OF TA UP BY 1
           DISPLAY "UP=" EA (IX OF EA)
           GOBACK.
       END PROGRAM W57PB919.
