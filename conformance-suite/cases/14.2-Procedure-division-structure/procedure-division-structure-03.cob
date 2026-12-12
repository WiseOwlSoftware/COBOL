      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: l1c22_pd_exec_order_nosections
      *> rules: [GR-14.2.3-1]
      *> accept: [85, 2002]
      *>---
      *> ISO §2023:14.2.3 GR1 — Format 2: execution begins with the sentence
      *> that precedes the first paragraph, then presentation order.
      *> RULE (14.2.3 GR1): "Execution begins with the first statement
      *> of the procedure division, excluding declaratives. Statements
      *> are then executed in the order in which they are presented for
      *> compilation, except where the rules indicate some other order."
      *> cite.py --check 14.2.3 "Execution begins with the first
      *>   statement of the procedure division, excluding declaratives"
      *>   -> OK  §2023:14.2.3 GR1  (General rules)
      *> cite.py --check 14.2.3 "Statements are then executed in the
      *>   order in which they are presented for compilation"
      *>   -> OK  §2023:14.2.3 GR1  (General rules)
      *> Format 2 (14.2.1): procedure-division-header [ sentence ] ...
      *> [ { paragraph-name-1. [ sentence ] ... } ... ].
      *> DERIVATION of every output line:
      *>  The first statement is DISPLAY "1 HEADER", in the unnamed
      *>  sentence before any paragraph: it runs first. The next
      *>  statement in presentation order is in the same sentence:
      *>  "2 HEADER". Then Q-PARA ("3 Q-PARA"), then C-PARA
      *>  ("4 C-PARA") and STOP RUN. An implementation that began at
      *>  the first paragraph would omit both HEADER lines; one that
      *>  ordered paragraphs by name would print C-PARA before Q-PARA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C22E.
       PROCEDURE DIVISION.
       PB4305-LEAD.
           DISPLAY "1 HEADER"
           DISPLAY "2 HEADER".
       Q-PARA.
           DISPLAY "3 Q-PARA".
       C-PARA.
           DISPLAY "4 C-PARA".
           EXIT PROGRAM.
       END PROGRAM L1C22E.
      *>--- test
      *> id: l1c22_pd_exec_order_sections
      *> rules: [GR-14.2.3-1]
      *> accept: [85, 2002]
      *>---
      *> ISO §2023:14.2.3 GR1 — Format 1: execution skips the declaratives,
      *> starts at the first statement, then follows presentation order.
      *> RULE (14.2.3 GR1): "Execution begins with the first statement
      *> of the procedure division, excluding declaratives. Statements
      *> are then executed in the order in which they are presented for
      *> compilation, except where the rules indicate some other order."
      *> cite.py --check 14.2.3 "Execution begins with the first
      *>   statement of the procedure division, excluding declaratives"
      *>   -> OK  §2023:14.2.3 GR1  (General rules)
      *> cite.py --check 14.2.3 "Statements are then executed in the
      *>   order in which they are presented for compilation"
      *>   -> OK  §2023:14.2.3 GR1  (General rules)
      *> Format 1 (14.2.1) lets a section hold zero sentences and lets
      *> sentences precede the section's first paragraph.
      *> DERIVATION of every output line:
      *>  The textually first statement (DISPLAY "DECL") is in the
      *>  declaratives, so it is excluded; no I-O error ever occurs, so
      *>  the USE procedure never runs and DECL never prints.
      *>  E-SEC is empty, so the first statement of the procedure
      *>  division is the unnamed sentence opening Z-SEC: "1 Z-SEC".
      *>  Presentation order then runs Y-PARA ("2 Y-PARA"), falls into
      *>  the next section A-SEC and its paragraphs X-PARA ("3 X-PARA")
      *>  and B-PARA ("4 B-PARA"), which ends the run. Names are chosen
      *>  in reverse alphabetic order so that no order but presentation
      *>  order yields 1, 2, 3, 4.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C22D.
       DATA DIVISION.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON INPUT.
       D-PARA.
           DISPLAY "DECL".
       END DECLARATIVES.
       E-SEC SECTION.
       Z-SEC SECTION.
       PB4305-LEAD.
           DISPLAY "1 Z-SEC".
       Y-PARA.
           DISPLAY "2 Y-PARA".
       A-SEC SECTION.
       X-PARA.
           DISPLAY "3 X-PARA".
       B-PARA.
           DISPLAY "4 B-PARA".
           EXIT PROGRAM.
       END PROGRAM L1C22D.
      *>--- test
      *> id: pb873_signed_argument_image_carried_formal
      *> rules: [GR-14.2.3-11, 1985-GR-X.5.1-3]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB6904: NOT PORTABLE. The expected output reads a
      *> signed item whose SIGN clause is absent or not SEPARATE: "the
      *> implementor will define the position and representation of the
      *> operational sign" (§1985:VI.5.12.4 GR4), so what a DISPLAY, a
      *> REDEFINES view or a byte copy shows of it is the
      *> implementor's. No portable program observes the expected
      *> lines, so the test stays out of the portable suite and WiseOwl
      *> alone runs it.
      * kb/Work PB873 - a SIGNED numeric argument crossing into a
      * separately-compiled program whose formal sees it as characters.
      * ISO 14.2.3 GR8: "If the argument is passed by reference, the
      * activated runtime element operates as if the formal parameter
      * occupies the same storage area as the argument."  GR9 (first
      * branch - no program-specifier, no NESTED phrase): the BY CONTENT
      * record is "of the same length as the argument" and the argument
      * is moved into it "without conversion".  So the formal sees the
      * argument's STORAGE - its operational sign included.
      * GR11: "references to data-name-1 ... are resolved in accordance
      * with their description in the linkage section" - LR is PIC
      * S9(4)V99, so LR is NEGATIVE and SUBTRACT 1 gives -13.34.
      * Sign characters: trailing over-punch, the documented IBM
      * convention (CONFORMANCE.md DOC-A.1-177): -4 is "M", -3 "L".
      * Derived:
      *   -12.34 in S9(4)V99 storage = 00123M (both arms)
      *   BY REFERENCE: LR - 1 = -13.34 -> the caller's SM = 00133M
      *   BY CONTENT: the callee's store never reaches SM - 00133M
      *   SIGN LEADING SEPARATE -123 is the 4 characters "-123"; a
      *   PIC X(4) formal sees them, and its MOVE "+124" is the
      *   caller's storage (GR8) - SL then holds +124.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB873MAIN85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SM  PIC S9(4)V99 VALUE -12.34.
       01 SL  PIC S9(3) SIGN LEADING SEPARATE VALUE -123.
       01  SL-E PIC +999.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "PB873REF85" USING BY REFERENCE SM.
           DISPLAY "AFTER-REF " SM.
           CALL "PB873REF85" USING BY CONTENT SM.
           DISPLAY "AFTER-CONTENT " SM.
           CALL "PB873CHR85" USING BY REFERENCE SL.
           MOVE SL TO SL-E
           DISPLAY "AFTER-CHAR " SL-E.
           EXIT PROGRAM.
       END PROGRAM PB873MAIN85.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB873REF85.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LR  PIC S9(4)V99.
       01 LRX REDEFINES LR PIC X(6).
       PROCEDURE DIVISION USING LR.
       SUB-PARA.
           DISPLAY "FORMAL-IMAGE " LRX.
           IF LR < 0
               DISPLAY "FORMAL-NEGATIVE"
           ELSE
               DISPLAY "FORMAL-NOT-NEGATIVE".
           SUBTRACT 1 FROM LR.
           EXIT PROGRAM.
       END PROGRAM PB873REF85.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB873CHR85.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LC  PIC X(4).
       PROCEDURE DIVISION USING LC.
       CHR-PARA.
           DISPLAY "CHAR-FORMAL " LC.
           MOVE "+124" TO LC.
           EXIT PROGRAM.
       END PROGRAM PB873CHR85.
      *>--- test
      *> id: l1c22_call_positional_formals
      *> rules: [GR-14.2.3-2, GR-14.2.3-5]
      *> accept: [85]
      *>---
      *> ISO §2023:14.2.3 GR2/GR5 — CALL USING arguments bind to the USING
      *> formal parameters by position, not by name.
      *> RULE (14.2.3 GR2): "The correspondence between the arguments
      *> and the formal parameters is established on a positional
      *> basis."
      *> RULE (14.2.3 GR5): "Data-name-1 is a formal parameter for the
      *> function, method, or program."
      *> cite.py --check 14.2.3 "The correspondence between the
      *>   arguments and the formal parameters is established on a
      *>   positional basis" -> OK  §2023:14.2.3 GR2  (General rules)
      *> cite.py --check 14.2.3 "Data-name-1 is a formal parameter for
      *>   the function, method, or program" -> OK  §2023:14.2.3 GR5
      *> cite.py --check 14.2.3 "If the argument is passed by
      *>   reference, the activated runtime element operates as if the
      *>   formal parameter occupies the same storage area as the
      *>   argument" -> OK  §2023:14.2.3 GR8  (General rules)
      *> The caller and the callee both name their items X and Y, and
      *> the CALL passes them in the OPPOSITE order: USING Y X. A
      *> name-based binding would print the opposite of every line.
      *> DERIVATION of every output line:
      *>  In L1C22H, formal 1 is X and formal 2 is Y. Argument 1 is the
      *>  caller's Y ("BBB"), argument 2 the caller's X ("AAA"), so by
      *>  position the callee's X is "BBB" and its Y is "AAA":
      *>  "IN X=BBB Y=AAA".
      *>  The callee's X is a formal parameter (GR5) passed by reference
      *>  (the default: cite.py --check 14.2.3 "If neither the BY
      *>  REFERENCE nor the BY VALUE phrase is specified prior to the
      *>  first parameter, the BY REFERENCE phrase is assumed" -> OK
      *>  §2023:14.2.3 GR4), so it occupies the caller's Y's
      *>  storage (GR8): MOVE "ZZZ" TO X changes the caller's Y and
      *>  leaves the caller's X alone: "OUT X=AAA Y=ZZZ".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C22G.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(3) VALUE "AAA".
       01 Y PIC X(3) VALUE "BBB".
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "L1C22H" USING Y X
           DISPLAY "OUT X=" X " Y=" Y
           EXIT PROGRAM.
       END PROGRAM L1C22G.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C22H.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X PIC X(3).
       01 Y PIC X(3).
       PROCEDURE DIVISION USING X Y.
       P-MAIN.
           DISPLAY "IN X=" X " Y=" Y
           MOVE "ZZZ" TO X
           EXIT PROGRAM.
       END PROGRAM L1C22H.
      *>--- test
      *> id: l1c22_positional_formals_oo_func
      *> rules: [GR-14.2.3-2, GR-14.2.3-5, GR-14.9.23.4-3]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> ISO §2023:14.2.3 GR2/GR5 — function reference, INVOKE USING, inline
      *> invocation and implicit SET property arguments bind by
      *> position.
      *> RULE (14.2.3 GR2): "The arguments passed from the activating
      *> element are: ... the arguments specified in the USING phrase of
      *> an INVOKE statement -- the arguments specified in an inline
      *> invocation of a method -- the arguments specified in a function
      *> reference -- the argument defined by the rules of an
      *> object-property for invocation of an implicit SET property
      *> method. The correspondence between the arguments and the
      *> formal parameters is established on a positional basis."
      *> RULE (14.2.3 GR5): "Data-name-1 is a formal parameter for the
      *> function, method, or program."
      *> cite.py --check 14.2.3 "the arguments specified in an inline
      *>   invocation of a method" -> OK  §2023:14.2.3 GR2  (General rules)
      *> cite.py --check 14.2.3 "the argument defined by the rules of
      *>   an object-property for invocation of an implicit SET property
      *>   method" -> OK  §2023:14.2.3 GR2  (General rules)
      *> cite.py --check 14.2.3 "The correspondence between the
      *>   arguments and the formal parameters is established on a
      *>   positional basis" -> OK  §2023:14.2.3 GR2  (General rules)
      *> cite.py --check 14.2.3 "Data-name-1 is a formal parameter for
      *>   the function, method, or program" -> OK  §2023:14.2.3 GR5
      *> (The CALL arm is pinned at 85 by
      *> l1c22_call_positional_formals.)
      *> The caller names its items X and Y; the function and the method
      *> name their formals X and Y too; every activation passes the
      *> caller's items in the OPPOSITE order (Y, X). A name-based
      *> binding would print AAABBB on the first three lines.
      *> DERIVATION of every output line (caller X = "AAA", Y = "BBB"):
      *>  F: FUNCTION L1C22F(Y X): formal 1 X gets "BBB", formal 2 Y
      *>     gets "AAA"; the function strings X then Y into its
      *>     returning item: "F=BBBAAA".
      *>  I: INVOKE L1C22M "CAT" USING Y X: method formal X = "BBB",
      *>     Y = "AAA", returns X then Y: "I=BBBAAA".
      *>  N: inline invocation L1C22M :: "CAT" (Y X): same binding:
      *>     "N=BBBAAA".
      *>  P: MOVE Y TO P OF L1C22M invokes the implicit SET property
      *>     method with the caller's Y ("BBB") as its one argument,
      *>     which becomes the value of factory item P: "P=BBB".
       IDENTIFICATION DIVISION.
       FUNCTION-ID. L1C22F.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X PIC X(3).
       01 Y PIC X(3).
       01 R PIC X(6).
       PROCEDURE DIVISION USING X Y RETURNING R.
       P-MAIN.
           STRING X Y DELIMITED BY SIZE INTO R
           GOBACK.
       END FUNCTION L1C22F.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C22J.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION L1C22F
           CLASS L1C22M
           PROPERTY P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(3) VALUE "AAA".
       01 Y PIC X(3) VALUE "BBB".
       01 W-R PIC X(6) VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION L1C22F(Y X) TO W-R
           DISPLAY "F=" W-R
           MOVE SPACES TO W-R
           INVOKE L1C22M "CAT" USING Y X RETURNING W-R
           DISPLAY "I=" W-R
           MOVE SPACES TO W-R
           MOVE L1C22M :: "CAT" (Y X) TO W-R
           DISPLAY "N=" W-R
           MOVE Y TO P OF L1C22M
           DISPLAY "P=" P OF L1C22M
           GOBACK.
       END PROGRAM L1C22J.
       IDENTIFICATION DIVISION.
       CLASS-ID. L1C22M.
       IDENTIFICATION DIVISION.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P PIC X(3) VALUE "---" PROPERTY.
       PROCEDURE DIVISION.
       METHOD-ID. CAT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X PIC X(3).
       01 Y PIC X(3).
       01 R PIC X(6).
       PROCEDURE DIVISION USING X Y RETURNING R.
       P-MAIN.
           STRING X Y DELIMITED BY SIZE INTO R.
       END METHOD CAT.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       END OBJECT.
       END CLASS L1C22M.
      *>--- test
      *> id: pb970_image_carried_packed_returning_invoke
      *> rules: [GR-14.2.3-8]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> kb/Work PB970 - the RETURNING and INVOKE arms of the one rule
      *> the 85 golden pb970_image_carried_binary_packed_argument pins
      *> for CALL USING: a PACKED-DECIMAL item seen through a REDEFINES
      *> (image-carried) crosses an activation boundary as its STORAGE.
      *> ISO 14.2.3 GR8: "If the argument is passed by reference, the
      *> activated runtime element operates as if the formal parameter
      *> occupies the same storage area as the argument."  14.6.5: "The
      *> result of the execution of a program, function, or method that
      *> specifies a RETURNING phrase in its procedure division header,
      *> is the content of the data item referenced by that RETURNING
      *> phrase."  14.8.2.3.3 rule 2a: for a method formal "the
      *> conformance rules are the same as for a COMPUTE statement".
      *> Derivation (no measured value is used):
      *>   RETURNING: the callee's returning item holds -123 (resp. the
      *>   method's -77 / -88); its content arrives in the receiver,
      *>   native or REDEFINED alike - RET-OK each time.
      *>   INVOKE BY REFERENCE: the method's formal occupies the
      *>   argument's storage, so its value is -42 and SUBTRACT 1 leaves
      *>   the caller's item at -43, from a native and a REDEFINED
      *>   argument, into a plain and a REDEFINED formal.  The REDEFINED
      *>   formal's bytes equal the method's LOCAL-STORAGE image of
      *>   -42 (same description, VALUE -42) - BYTES-OK.
      *>   INVOKE BY CONTENT: the formal holds the COMPUTE of the
      *>   argument (-42) into its description - BYTES-OK, VALUE-OK -
      *>   and the caller's item is untouched: -42.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB970MAIN02.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB970C02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O   USAGE OBJECT REFERENCE PB970C02.
       01 NP  PIC S9(5) COMP-3 VALUE -42.
       01 RP  PIC S9(5) COMP-3 VALUE -42.
       01 RPX REDEFINES RP PIC X(3).
       01 RR  PIC S9(5) COMP-3.
       01 RRX REDEFINES RR PIC X(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "PB970RT02" RETURNING NP.
           IF NP = -123 DISPLAY "CALL-RET-NAT-OK"
                   ELSE DISPLAY "CALL-RET-NAT-BAD".
           CALL "PB970RT02" RETURNING RR.
           IF RR = -123 DISPLAY "CALL-RET-RED-OK"
                   ELSE DISPLAY "CALL-RET-RED-BAD".
           INVOKE PB970C02 "NEW" RETURNING O.
           MOVE -42 TO NP.
           INVOKE O "MN" USING BY REFERENCE NP RETURNING RR.
           IF NP = -43 DISPLAY "INV-NAT-NAT-OK"
                   ELSE DISPLAY "INV-NAT-NAT-BAD".
           IF RR = -77 DISPLAY "INV-RET-RED-OK"
                   ELSE DISPLAY "INV-RET-RED-BAD".
           INVOKE O "MN" USING BY REFERENCE RP RETURNING RR.
           IF RP = -43 DISPLAY "INV-RED-NAT-OK"
                   ELSE DISPLAY "INV-RED-NAT-BAD".
           MOVE -42 TO NP RP.
           INVOKE O "MR" USING BY REFERENCE NP.
           IF NP = -43 DISPLAY "INV-NAT-RED-OK"
                   ELSE DISPLAY "INV-NAT-RED-BAD".
           INVOKE O "MR" USING BY REFERENCE RP.
           IF RP = -43 DISPLAY "INV-RED-RED-OK"
                   ELSE DISPLAY "INV-RED-RED-BAD".
           MOVE -42 TO RP.
           INVOKE O "MR" USING BY CONTENT RP.
           IF RP = -42 DISPLAY "INV-CONTENT-OK"
                   ELSE DISPLAY "INV-CONTENT-BAD".
           INVOKE O "MQ" RETURNING NP.
           IF NP = -88 DISPLAY "INV-RET-NAT-OK"
                   ELSE DISPLAY "INV-RET-NAT-BAD".
           GOBACK.
       END PROGRAM PB970MAIN02.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB970RT02.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R   PIC S9(5) COMP-3.
       01 RX  REDEFINES R PIC X(3).
       PROCEDURE DIVISION RETURNING R.
       RT-PARA.
           MOVE -123 TO R.
           GOBACK.
       END PROGRAM PB970RT02.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB970C02 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. MN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L   PIC S9(5) COMP-3.
       01 R   PIC S9(5) COMP-3.
       PROCEDURE DIVISION USING L RETURNING R.
       MN-PARA.
           SUBTRACT 1 FROM L.
           MOVE -77 TO R.
       END METHOD MN.
       METHOD-ID. MR.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 E   PIC S9(5) COMP-3 VALUE -42.
       01 EX  REDEFINES E PIC X(3).
       LINKAGE SECTION.
       01 L   PIC S9(5) COMP-3.
       01 LX  REDEFINES L PIC X(3).
       PROCEDURE DIVISION USING L.
       MR-PARA.
           IF LX = EX DISPLAY "MR-BYTES-OK" ELSE DISPLAY "MR-BYTES-BAD".
           IF L = -42 DISPLAY "MR-VALUE-OK" ELSE DISPLAY "MR-VALUE-BAD".
           SUBTRACT 1 FROM L.
       END METHOD MR.
       METHOD-ID. MQ.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R   PIC S9(5) COMP-3.
       01 RX  REDEFINES R PIC X(3).
       PROCEDURE DIVISION RETURNING R.
       MQ-PARA.
           MOVE -88 TO R.
       END METHOD MQ.
       END OBJECT.
       END CLASS PB970C02.
      *>--- test
      *> id: pb992_character_channel_numeric
      *> rules: [GR-14.2.3-8]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB6842: NOT PORTABLE. The test DISPLAYs a numeric item holding the characters a character channel stored
      *> in it, and the item's own printed form is what it observes: "Any conversion of data required between literal-1
      *> or the data item referenced by identifier-1 and the device is defined by the implementor" (§2023:14.9.11.4 GR1).
      *> An edited view re-edits the value and removes the characters the test pins.
      *>
      *> kb/Work PB992 - a numeric USAGE DISPLAY item that a CHARACTER CHANNEL writes holds the characters it is
      *> given, whatever they are. Three channels, each derived from the standard before measuring:
      *>
      *> (1) ISO 14.9.25.4 GR4 (cite.py --check 14.9.25.4 "Any move that is not an elementary move, and does
      *>     not reference a variable-length group, is treated exactly as if it were an alphanumeric to
      *>     alphanumeric elementary move, except that there is no conversion of data from one form of internal
      *>     representation to another" -> OK 14.9.25.4 4)). MOVE G TO H stores G's characters into H unconverted.
      *> (2) ISO 14.2.3 GR8 (cite.py --check 14.2.3 "occupies the same storage area as the argument" -> OK
      *>     14.2.3 8)) with 14.8.2.3.2 rule 1 (cite.py --check 14.8.2.3.2 "the formal parameter shall be of the
      *>     same length as the corresponding argument" -> OK 14.8.2.3.2 1)): a Format-1 CALL pairs a numeric
      *>     argument with a PIC X(3) formal of the same length, and the formal's store IS the argument's store.
      *> (3) The same GR8 read the other way: a PIC X(3) argument's characters ARE the numeric formal's content.
      *>
      *> DERIVED VALUES (none depends on how the compiler keeps the item):
      *>   H=[   ]      three spaces - GR4 moves the group's characters, no conversion.
      *>   S=[12AB]     the four characters of G2, no conversion - a SIGNED item is no exception.
      *>   H NOT NUMERIC  spaces are not digits (the NUMERIC class test).
      *>   A=[   ]      the callee moved SPACES into its PIC X(3) formal, which occupies A's storage.
      *>   N=[ABC]      the callee's PIC 9(3) formal occupies the storage of the PIC X(3) argument C.
      *>   K=0015 / K+1=0016   an ordinary numeric crossing still computes: 10 + 5, then ADD 1.
      *> Before PB992 H, A and N displayed 000 and S displayed 012B - a native carrier held a VALUE decoded
      *> from the characters, never the characters themselves.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB992CH.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 GX PIC X(3) VALUE SPACES.
       01 G2.
          05 G2X PIC X(4) VALUE "12AB".
       01 H PIC 9(3) VALUE 123.
       01 S PIC S9(3)V9 VALUE -12.5.
       01 A PIC 9(3) VALUE 456.
       01 C PIC X(3) VALUE "ABC".
       01 K PIC 9(4) VALUE 10.
       PROCEDURE DIVISION.
       PB4305-LEAD.
           MOVE G TO H
           DISPLAY "H=[" H "]"
           MOVE G2 TO S
           DISPLAY "S=[" S "]"
           IF H IS NUMERIC
               DISPLAY "H NUMERIC"
           ELSE
               DISPLAY "H NOT NUMERIC"
           END-IF
           CALL "PB992SP" USING A
           DISPLAY "A=[" A "]"
           CALL "PB992RD" USING C
           CALL "PB992AD" USING K
           DISPLAY "K=" K
           ADD 1 TO K
           DISPLAY "K+1=" K
           EXIT PROGRAM.
       END PROGRAM PB992CH.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB992SP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 F PIC X(3).
       PROCEDURE DIVISION USING F.
       PB4305-LEAD.
           MOVE SPACES TO F
           EXIT PROGRAM.
       END PROGRAM PB992SP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB992RD.
       DATA DIVISION.
       LINKAGE SECTION.
       01 N PIC 9(3).
       PROCEDURE DIVISION USING N.
       PB4305-LEAD.
           DISPLAY "N=[" N "]"
           EXIT PROGRAM.
       END PROGRAM PB992RD.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB992AD.
       DATA DIVISION.
       LINKAGE SECTION.
       01 M PIC 9(4).
       PROCEDURE DIVISION USING M.
       PB4305-LEAD.
           ADD 5 TO M
           EXIT PROGRAM.
       END PROGRAM PB992AD.
      *>--- test
      *> id: pb970_image_carried_binary_packed_argument
      *> rules: [GR-14.2.3-8, GR-14.2.3-9]
      *> accept: [85]
      *> portable: unverified
      *>---
      * kb/Work PB970 - a BINARY / PACKED-DECIMAL argument crossing the
      * CALL boundary where EITHER side sees it through a REDEFINES
      * (an image-carried item).  ISO 14.2.3 GR8: "If the argument is
      * passed by reference, the activated runtime element operates as
      * if the formal parameter occupies the same storage area as the
      * argument."  GR9 (first branch - no program-specifier, no NESTED
      * phrase): the BY CONTENT record is "of the same length as the
      * argument" and the argument is moved into it "without
      * conversion".  So the formal sees the argument's STORAGE BYTES,
      * whatever the byte form, and a BY REFERENCE store is the
      * caller's storage.
      * Derivation (no measured value is used):
      *   The callee's own WORKING-STORAGE item E has the SAME
      *   description as the argument and VALUE -42 (resp. -7), so its
      *   REDEFINES view EX is the storage image of -42 (resp. -7).
      *   GR8/GR9 => the formal's view LX holds exactly those bytes:
      *   BYTES-OK, and the formal's value is -42 (resp. -7): VALUE-OK.
      *   BY REFERENCE, SUBTRACT 1 => the caller's item is -43 (-8).
      *   BY CONTENT, the store never reaches the caller: still -43.
      *   Each arm is run from a NATIVE argument and from a REDEFINED
      *   (image-carried) argument, into a REDEFINED formal and into a
      *   plain one - the four pairings of the one rule.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB970MAIN85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NP  PIC S9(5) COMP-3 VALUE -42.
       01 RP  PIC S9(5) COMP-3 VALUE -42.
       01 RPX REDEFINES RP PIC X(3).
       01 NB  PIC S9(4) COMP VALUE -7.
       01 RB  PIC S9(4) COMP VALUE -7.
       01 RBX REDEFINES RB PIC X(2).
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "PB970PK85" USING BY REFERENCE NP.
           IF NP = -43 DISPLAY "NP-REF-OK" ELSE DISPLAY "NP-REF-BAD".
           CALL "PB970PK85" USING BY REFERENCE RP.
           IF RP = -43 DISPLAY "RP-REF-OK" ELSE DISPLAY "RP-REF-BAD".
           MOVE -42 TO RP.
           CALL "PB970PN85" USING BY REFERENCE RP.
           IF RP = -43 DISPLAY "RP-NAT-OK" ELSE DISPLAY "RP-NAT-BAD".
           MOVE -42 TO RP.
           CALL "PB970PK85" USING BY CONTENT RP.
           IF RP = -42 DISPLAY "RP-CON-OK" ELSE DISPLAY "RP-CON-BAD".
           CALL "PB970BK85" USING BY REFERENCE NB.
           IF NB = -8 DISPLAY "NB-REF-OK" ELSE DISPLAY "NB-REF-BAD".
           CALL "PB970BK85" USING BY REFERENCE RB.
           IF RB = -8 DISPLAY "RB-REF-OK" ELSE DISPLAY "RB-REF-BAD".
           EXIT PROGRAM.
       END PROGRAM PB970MAIN85.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB970PK85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E   PIC S9(5) COMP-3 VALUE -42.
       01 EX  REDEFINES E PIC X(3).
       LINKAGE SECTION.
       01 L   PIC S9(5) COMP-3.
       01 LX  REDEFINES L PIC X(3).
       PROCEDURE DIVISION USING L.
       PK-PARA.
           IF LX = EX DISPLAY "PK-BYTES-OK" ELSE DISPLAY "PK-BYTES-BAD".
           IF L = -42 DISPLAY "PK-VALUE-OK" ELSE DISPLAY "PK-VALUE-BAD".
           SUBTRACT 1 FROM L.
           EXIT PROGRAM.
       END PROGRAM PB970PK85.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB970PN85.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L   PIC S9(5) COMP-3.
       PROCEDURE DIVISION USING L.
       PN-PARA.
           IF L = -42 DISPLAY "PN-VALUE-OK" ELSE DISPLAY "PN-VALUE-BAD".
           SUBTRACT 1 FROM L.
           EXIT PROGRAM.
       END PROGRAM PB970PN85.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB970BK85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E   PIC S9(4) COMP VALUE -7.
       01 EX  REDEFINES E PIC X(2).
       LINKAGE SECTION.
       01 L   PIC S9(4) COMP.
       01 LX  REDEFINES L PIC X(2).
       PROCEDURE DIVISION USING L.
       BK-PARA.
           IF LX = EX DISPLAY "BK-BYTES-OK" ELSE DISPLAY "BK-BYTES-BAD".
           IF L = -7 DISPLAY "BK-VALUE-OK" ELSE DISPLAY "BK-VALUE-BAD".
           SUBTRACT 1 FROM L.
           EXIT PROGRAM.
       END PROGRAM PB970BK85.
      *>--- test
      *> id: pb2587_content_move_leg
      *> rules: [GR-14.2.3-9]
      *> accept: [2002]
      *> portable: unverified
      *> main: yes
      *>---
      *> kb/Work PB2587 - ISO 14.2.3 GR9, second regime: for "a program
      *> for which there is a program-specifier in the REPOSITORY
      *> paragraph of the activating runtime element", "a program and
      *> the NESTED phrase", "a method" and "a function", a BY CONTENT
      *> argument is moved into a record of the FORMAL's description:
      *> "if the formal parameter is numeric, a COMPUTE statement ...
      *> otherwise, a MOVE statement". Before the fix every CALL lane
      *> adopted the argument's image unconverted for an identifier.
      *> EXPECTED VALUES, DERIVED (14.9.25.4 GR4/GR6; 14.6.8):
      *>  J1 A4 "ABCD" into X(6) JUSTIFIED RIGHT: GR6 a) alignment per
      *>     14.6.8, a justified receiver right-justifies  => [  ABCD]
      *>  J2 literal "AB" into the same formal           => [    AB]
      *>  J3 group GA ("AB" + 9(2) 12) into the same formal: GR4's
      *>     group move "as if ... alphanumeric to alphanumeric
      *>     elementary", no conversion, still justified  => [  AB12]
      *>  X1 S9(3) -12 into X(4): GR6 a) "the operational sign is not
      *>     moved", the three digit positions           => [012 ]
      *>  X2 9(4) COMP 1234 into X(4): the usage is converted to the
      *>     receiver's (GR6 a)), never the binary bytes  => [1234]
      *>  E1 9(4) 1234 into ZZ,ZZ9: edited into the mask  => [ 1,234]
      *>  E2 X(5) "12345" into ZZ,ZZ9: an alphanumeric sender into a
      *>     numeric-edited receiver is an unsigned integer, edited
      *>                                                 => [12,345]
      *>  E3 group GA into ZZ,ZZ9: GR4 - no editing      => [AB12  ]
      *>  A1 A4 into XX/XX: simple insertion editing     => [AB/CD]
      *>  A2 SPACE into XX/XX: the fill is edited too (C: and I:)
      *>                                                 => [  /  ]
      *>  B1 PIC 1(2) B"11" into PIC 1(4): 14.6.8 boolean zero fill
      *>                                                 => [1100]
      *>  F1 "AB" into a function's X(6) JUSTIFIED RIGHT formal
      *>                                                 => [    AB]
      *>  U1 S9(3) -12 into the X(3) formal of P2587U, a program with
      *>     NO program-specifier: GR9's first regime, "moved to this
      *>     allocated record without conversion" - the storage image,
      *>     its trailing operational sign overpunched (DOC-A.1 sign
      *>     representation, --sign-encoding ibm)         => [01K]
      *> C: lines are the CALL lane - each program's details are the
      *> prototype definitions below (12.3.8.4 GR10 b)), and the record
      *> is filled under GR9's program-specifier regime; U: the
      *> activation boundary for a program with
      *> no program-specifier; F: the function, whose definition
      *> precedes the activation; I: the INVOKE lane.
      *> kb/Work PB2103 - 12.3.8.3 SR14: P2587J, P2587X, P2587E, P2587A, P2587B are defined AFTER the REPOSITORY
      *> paragraph that names them, so no definition was "specified previously"; the program prototype
      *> definitions ahead of every unit (10.6.2 SR1) supply 12.3.8.4 GR10 b)'s details.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P2587J IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(6) JUSTIFIED RIGHT.
       PROCEDURE DIVISION USING L.
       END PROGRAM P2587J.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P2587X IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(4).
       PROCEDURE DIVISION USING L.
       END PROGRAM P2587X.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P2587E IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC ZZ,ZZ9.
       PROCEDURE DIVISION USING L.
       END PROGRAM P2587E.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P2587A IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC XX/XX.
       PROCEDURE DIVISION USING L.
       END PROGRAM P2587A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P2587B IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 1(4).
       PROCEDURE DIVISION USING L.
       END PROGRAM P2587B.
       IDENTIFICATION DIVISION.
       CLASS-ID. P2587K INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY. CLASS BASE CLASS P2587K.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. MJ.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(6) JUSTIFIED RIGHT.
       PROCEDURE DIVISION USING L.
           DISPLAY "I:J=[" L "]"
           GOBACK.
       END METHOD MJ.
       IDENTIFICATION DIVISION.
       METHOD-ID. ME.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC ZZ,ZZ9.
       PROCEDURE DIVISION USING L.
           DISPLAY "I:E=[" L "]"
           GOBACK.
       END METHOD ME.
       IDENTIFICATION DIVISION.
       METHOD-ID. MA.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC XX/XX.
       PROCEDURE DIVISION USING L.
           DISPLAY "I:A=[" L "]"
           GOBACK.
       END METHOD MA.
       END OBJECT.
       END CLASS P2587K.

       IDENTIFICATION DIVISION.
       FUNCTION-ID. P2587F.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(6) JUSTIFIED RIGHT.
       01 R PIC X(6).
       PROCEDURE DIVISION USING L RETURNING R.
           MOVE L TO R
           GOBACK.
       END FUNCTION P2587F.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. P2587M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P2587K
           FUNCTION P2587F
           PROGRAM P2587J
           PROGRAM P2587X
           PROGRAM P2587E
           PROGRAM P2587A
           PROGRAM P2587B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE P2587K.
       01 A4 PIC X(4) VALUE "ABCD".
       01 A5 PIC X(5) VALUE "12345".
       01 SN PIC S9(3) VALUE -12.
       01 NC PIC 9(4) COMP VALUE 1234.
       01 N4 PIC 9(4) VALUE 1234.
       01 B2 PIC 1(2) VALUE B"11".
       01 GA.
          05 GA1 PIC X(2) VALUE "AB".
          05 GA2 PIC 9(2) VALUE 12.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE P2587K "NEW" RETURNING O
           CALL P2587J USING BY CONTENT A4
           INVOKE O "MJ" USING BY CONTENT A4
           CALL P2587J USING BY CONTENT "AB"
           INVOKE O "MJ" USING BY CONTENT "AB"
           CALL P2587J USING BY CONTENT GA
           INVOKE O "MJ" USING BY CONTENT GA
           CALL P2587X USING BY CONTENT SN
           CALL P2587X USING BY CONTENT NC
           CALL P2587E USING BY CONTENT N4
           INVOKE O "ME" USING BY CONTENT N4
           CALL P2587E USING BY CONTENT A5
           CALL P2587E USING BY CONTENT GA
           INVOKE O "ME" USING BY CONTENT GA
           CALL P2587A USING BY CONTENT A4
           CALL P2587A USING BY CONTENT SPACE
           CALL P2587B USING BY CONTENT B2
           INVOKE O "MA" USING BY CONTENT SPACE
           CALL "P2587U" USING BY CONTENT SN
           DISPLAY "F:J=[" FUNCTION P2587F("AB") "]"
           STOP RUN.
       END PROGRAM P2587M.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. P2587J.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(6) JUSTIFIED RIGHT.
       PROCEDURE DIVISION USING L.
           DISPLAY "C:J=[" L "]"
           GOBACK.
       END PROGRAM P2587J.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. P2587X.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(4).
       PROCEDURE DIVISION USING L.
           DISPLAY "C:X=[" L "]"
           GOBACK.
       END PROGRAM P2587X.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. P2587E.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC ZZ,ZZ9.
       PROCEDURE DIVISION USING L.
           DISPLAY "C:E=[" L "]"
           GOBACK.
       END PROGRAM P2587E.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. P2587A.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC XX/XX.
       PROCEDURE DIVISION USING L.
           DISPLAY "C:A=[" L "]"
           GOBACK.
       END PROGRAM P2587A.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. P2587B.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 1(4).
       PROCEDURE DIVISION USING L.
           DISPLAY "C:B=[" L "]"
           GOBACK.
       END PROGRAM P2587B.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. P2587U.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(3).
       PROCEDURE DIVISION USING L.
           DISPLAY "U:X=[" L "]"
           GOBACK.
       END PROGRAM P2587U.
      *>--- test
      *> id: pb970_pointer_by_content_storage_image
      *> rules: [GR-14.2.3-9, DOC-A.1-216, DOC-A.1-217]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> kb/Work PB970 arm 2 - a POINTER / PROGRAM-POINTER argument
      *> passed BY CONTENT to a same-length NON-POINTER formal of a
      *> program called with no program-specifier and no NESTED
      *> phrase arrives as the pointer's STORAGE IMAGE.
      *> ISO 14.8.2.3.3 rule 1: "the formal parameter shall be of the
      *> same length as the corresponding argument" - the whole rule
      *> when the formal is not of class object or pointer, so a
      *> POINTER into PIC X(8) or BINARY-DOUBLE conforms.
      *> ISO 14.2.3 GR9: "That argument is moved to this allocated
      *> record without conversion" - the formal holds the pointer's
      *> 8 storage positions, in a record that does not occupy the
      *> argument's storage.
      *> The 8 positions are docs/CONFORMANCE.md DOC-A.1-216: NULL
      *> (any category) is eight X"00"; a data-pointer is its storage
      *> area's base plus its displacement as a big-endian 64-bit
      *> integer; a program-pointer is a distinct nonzero token.
      *> Derivation (no measured value is used):
      *>   NULL P            -> all LOW-VALUE           NULL-IMAGE DIFF
      *>   P = ADDRESS OF W  -> nonzero                 NONNULL DIFF
      *>   Q = P             -> equal pointers, equal images: SAME
      *>   the callee's MOVE ALL "Z" reaches only its record: P = Q
      *>   read as BINARY-DOUBLE: SET P UP BY 3 moves it +3, DOWN BY 3
      *>   moves it -3 (base + displacement)
      *>   PP = ENTRY        -> nonzero, not the data token: DIFF
      *>   PP NULL, then P NULL -> NULL-IMAGE DIFF, then SAME (every
      *>   category's NULL is the zero address)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB970PTR02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P  USAGE POINTER.
       01 Q  USAGE POINTER.
       01 PP USAGE PROGRAM-POINTER.
       01 W  PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
           CALL "PB970PTRC" USING BY CONTENT P
           SET P TO ADDRESS OF W
           SET Q TO P
           CALL "PB970PTRC" USING BY CONTENT P
           IF P = Q
               DISPLAY "CALLER-POINTER-UNCHANGED"
           ELSE
               DISPLAY "CALLER-POINTER-CHANGED"
           END-IF
           CALL "PB970PTRC" USING BY CONTENT Q
           CALL "PB970PTRN" USING BY CONTENT P
           SET P UP BY 3
           CALL "PB970PTRN" USING BY CONTENT P
           SET P DOWN BY 3
           CALL "PB970PTRN" USING BY CONTENT P
           SET PP TO ENTRY "PB970PTRC"
           CALL "PB970PTRC" USING BY CONTENT PP
           SET PP TO NULL
           CALL "PB970PTRC" USING BY CONTENT PP
           SET P TO NULL
           CALL "PB970PTRC" USING BY CONTENT P
           GOBACK.
       END PROGRAM PB970PTR02.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB970PTRC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 LAST-IMAGE PIC X(8) VALUE SPACES.
       01 KIND       PIC X(13).
       01 AGE        PIC X(4).
       LINKAGE SECTION.
       01 L PIC X(8).
       PROCEDURE DIVISION USING L.
           IF L = LOW-VALUES
               MOVE "NULL-IMAGE" TO KIND
           ELSE
               MOVE "NONNULL-IMAGE" TO KIND
           END-IF
           IF L = LAST-IMAGE
               MOVE "SAME" TO AGE
           ELSE
               MOVE "DIFF" TO AGE
           END-IF
           DISPLAY "C " KIND " " AGE
           MOVE L TO LAST-IMAGE
           MOVE ALL "Z" TO L
           GOBACK.
       END PROGRAM PB970PTRC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB970PTRN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PREV  USAGE BINARY-DOUBLE VALUE 0.
       01 DIFF  PIC +9(4).
       LINKAGE SECTION.
       01 N USAGE BINARY-DOUBLE.
       PROCEDURE DIVISION USING N.
           IF PREV = 0
               DISPLAY "N FIRST"
           ELSE
               COMPUTE DIFF = N - PREV
               DISPLAY "N DIFF " DIFF
           END-IF
           MOVE N TO PREV
           GOBACK.
       END PROGRAM PB970PTRN.
      *>--- test
      *> id: pb2549_runtime_located_call_landing
      *> rules: [GR-14.2.3-9, GR-14.2.3-10]
      *> accept: [2002]
      *> portable: unverified
      *> main: yes
      *>---
      *> kb/Work PB2549 - a CALL whose activating element holds no
      *> signature of the activated program lands each BY CONTENT and
      *> BY VALUE argument into the formal's description at run time.
      *> 14.2.3 GR9, BY CONTENT: for "a program for which there is no
      *> program-specifier in the REPOSITORY paragraph of the
      *> activating runtime element" the argument "is moved to this
      *> allocated record without conversion" (case 6: the image 1234
      *> of 12.34); for "a program for which there is a
      *> program-specifier" the record is "a data item with the same
      *> description and the same number of bytes as the formal
      *> parameter" and "if the formal parameter is numeric, a COMPUTE
      *> statement without the ROUNDED phrase" fills it (cases 1-5, 7).
      *> 14.2.3 GR10, BY VALUE: "a data item of the same description
      *> as the formal parameter", filled by the same COMPUTE (case 8).
      *> A CALL by data-name holds no compile-time signature, so its
      *> argument lands at run time; a CALL of a program-prototype-name
      *> lands by the prototype's details, which the prototype
      *> definitions below supply (12.3.8.4 GR10 b)); the two lanes
      *> state one rule, so each case's value is the same either way.
      *> 14.7.5: the COMPUTE has no SIZE ERROR
      *> phrase, so with EC-SIZE-TRUNCATION checking off the low-order
      *> digits are stored (CONFORMANCE DOC-A.1-70: 1234 into 9(3) is
      *> 234), and with it on the activating element's condition is
      *> raised before the program is entered (K1, E1).
      *> kb/Work PB2103 - 12.3.8.3 SR14: P2549N3, P2549N4, P2549S5, P2549V4 are defined AFTER the REPOSITORY
      *> paragraph that names them, so no definition was "specified previously"; the program prototype
      *> definitions ahead of every unit (10.6.2 SR1) supply 12.3.8.4 GR10 b)'s details.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P2549N3 IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 9(3).
       PROCEDURE DIVISION USING L.
       END PROGRAM P2549N3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P2549N4 IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 9(4).
       PROCEDURE DIVISION USING L.
       END PROGRAM P2549N4.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P2549S5 IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC S9(5)V9 SIGN LEADING SEPARATE.
       PROCEDURE DIVISION USING L.
       END PROGRAM P2549S5.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P2549V4 IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 9(4).
       PROCEDURE DIVISION USING BY VALUE L.
       END PROGRAM P2549V4.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P2549M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM P2549N3
           PROGRAM P2549N4
           PROGRAM P2549S5
           PROGRAM P2549V4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N4 PIC 9(4) VALUE 1234.
       01 SN PIC S9(3)V99 VALUE -12.34.
       01 D4 PIC 9(2)V99 VALUE 12.34.
       01 TGT PIC X(8).
       PROCEDURE DIVISION.
           DISPLAY "01"
           CALL P2549N3 USING BY CONTENT N4
           DISPLAY "02"
           CALL P2549N3 USING BY CONTENT 12
           DISPLAY "03"
           CALL P2549N3 USING BY CONTENT ZERO
           DISPLAY "04"
           CALL P2549S5 USING BY CONTENT SN
           DISPLAY "05"
           MOVE "P2549N3" TO TGT
           CALL TGT USING BY CONTENT N4
           DISPLAY "06"
           MOVE "P2549U4" TO TGT
           CALL TGT USING BY CONTENT D4
           DISPLAY "07"
           CALL P2549N4 USING BY CONTENT D4
           DISPLAY "08"
           CALL P2549V4 USING BY VALUE D4
           CALL "P2549K"
           CALL "P2549E"
           STOP RUN.
       END PROGRAM P2549M.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P2549N3.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 9(3).
       PROCEDURE DIVISION USING L.
           DISPLAY "   N3 GOT " L
           GOBACK.
       END PROGRAM P2549N3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P2549N4.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 9(4).
       PROCEDURE DIVISION USING L.
           DISPLAY "   N4 GOT " L
           GOBACK.
       END PROGRAM P2549N4.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P2549U4.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 9(4).
       PROCEDURE DIVISION USING L.
           DISPLAY "   U4 GOT " L
           GOBACK.
       END PROGRAM P2549U4.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P2549S5.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC S9(5)V9 SIGN LEADING SEPARATE.
       PROCEDURE DIVISION USING L.
           DISPLAY "   S5 GOT " L
           GOBACK.
       END PROGRAM P2549S5.
       >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P2549K.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM P2549N3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BIG PIC 9(4) VALUE 1234.
       01 FITS PIC 9(4) VALUE 0123.
       01 TGT PIC X(8) VALUE "P2549N3".
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       H-P.
           DISPLAY "   EC=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           DISPLAY "K1"
           CALL TGT USING BY CONTENT BIG
           DISPLAY "K2"
           CALL TGT USING BY CONTENT FITS
           GOBACK.
       END PROGRAM P2549K.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P2549E.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM P2549V4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BIG PIC 9(5) VALUE 12345.
       01 FITS PIC 9(2)V99 VALUE 12.34.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       H-P.
           DISPLAY "   EC=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           DISPLAY "E1"
           CALL P2549V4 USING BY VALUE BIG
           DISPLAY "E2"
           CALL P2549V4 USING BY VALUE FITS
           GOBACK.
       END PROGRAM P2549E.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P2549V4.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 9(4).
       PROCEDURE DIVISION USING BY VALUE L.
           DISPLAY "   V4 GOT " L
           GOBACK.
       END PROGRAM P2549V4.
      *>--- test
      *> id: l1c22-method-prototype-statement
      *> rules: [SR-14.2.2-11]
      *> portable: unverified
      *>---
      *> ISO §2023:14.2.2 SR11 — a method prototype (a method in an
      *> interface) whose procedure division holds a statement.
      *> RULE (14.2.2 SR11): "A procedure division in a method prototype
      *> shall contain only a procedure division header."
      *> cite.py --check 14.2.2 "A procedure division in a method
      *>   prototype shall contain only a procedure division header"
      *>   -> OK  §2023:14.2.2 SR11  (Syntax rules)
      *> cite.py --check 14.1 "The procedure division in an interface
      *>   contains method prototypes" -> OK  §2023:14.1   (General)
      *> Interface L1C22I's method SPEAK is a method prototype (14.1);
      *> its procedure division carries a paragraph and a DISPLAY
      *> statement after the header, so SR11 is violated. The same
      *> restriction is restated for every prototype kind at 10.6.2
      *> SR4 f) (cite.py --check 10.6.2 "The procedure division shall
      *> contain only a procedure division header" -> OK  §2023:10.6.2
      *> 4) f)).
      *> Removing P-MAIN and its DISPLAY yields a valid program.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. L1C22I.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       PROCEDURE DIVISION.
       P-MAIN.
           DISPLAY "MEOW".
       END METHOD SPEAK.
       END INTERFACE L1C22I.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C22N.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM L1C22N.
