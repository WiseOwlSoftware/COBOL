*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb896_zero_length_group_sender
*> rules: [GR-8.5.4-1, GR-14.9.25.4-1]
*> accept: [2014]
*> portable: unverified
*>---
      *> kb/Work PB896 - A ZERO-LENGTH GROUP SENDER TAKES GR1's ROUTE, WHICH CHANGES THE MOVE'S KIND.
      *> Every expected line below is derived from the rule text, never from a run.
      *>
      *> ISO 8.5.4 - "A zero-length item is a data item or a literal whose minimum length is zero and whose
      *>   length at runtime is zero", and item 1 of its enumeration is "A group data item containing only an
      *>   occurs-depending table in which the number of occurrences is zero". ZG below is exactly that shape:
      *>   its one member is an OCCURS 0 TO 5 DEPENDING table, and 13.18.38 SR16 permits integer-1 to be zero.
      *> ISO 14.9.25.4 GR1 - "If identifier-1 is a zero-length item, it is as if literal-1 were specified as a
      *>   zero-length literal."
      *> ISO 14.9.25.4 GR2 - "If literal-1 is an alphanumeric or national zero-length literal and the receiving
      *>   operand is other than a dynamic-length elementary item, literal-1 is treated as if it were the
      *>   figurative constant SPACE."
      *> ISO 14.9.25.4 GR4 - "Any move in which the sending operand is either a literal or an elementary item and
      *>   the receiving item is an elementary item is an elementary move." THE SUBSTITUTED SENDER IS A LITERAL,
      *>   so the statement is no longer GR4's group move - which is why the group path could not carry the rule.
      *> ISO 8.3.3.6.4 GR2 - a figurative constant is repeated to the length of the associated item.
      *> ISO 13.18.38.4 GR8 a) - with data-name-1 outside the group, only the part of the table area the
      *>   DEPENDING item specifies is used, which is what makes L3/L4's non-zero extent "125".
      *>
      *> EDITION: --std 2014. Neither 8.5.4 nor 13.18.38 SR16's zero integer-1 carries an edition marker and
      *> Annex E lists no change to either, but the zero-length literal the program also moves is a COBOL-2014
      *> introduction (kb/Work PB895, VCR row 7.30), so 2014 is the oldest edition that can compile it.
      *>
      *> EXPECTED OUTPUT, DERIVED FROM THE SPEC:
      *>
      *> L1NUM=[   ]   N = 0, so ZG is a zero-length item; GR1 substitutes a zero-length literal, GR2 the
      *>               figurative SPACE, GR4 makes the move ELEMENTARY, and 8.3.3.6.4 GR2 repeats the space over
      *>               all three receiving positions. (The group route, which GR1 replaces, stored 000.)
      *> L1EDIT=[   ]  The same substitution into a numeric-edited receiver: three space positions, not an
      *>               edited zero.
      *> L1ALPH=[    ] And into an alphanumeric one: four spaces.
      *> L2* = L1*     THE DISCRIMINATOR: the SAME three receivers under a written zero-length literal. GR1's
      *>               substitution makes the two statements the same statement, so the two answers are owed to
      *>               be equal - CONTROL=SAME - and a compiler that routes the group sender through the group
      *>               move disagrees on the numeric receiver alone.
      *> L3NUM=125     The complement: with N = 3 the sending operand is NOT zero-length, GR1's antecedent fails
      *>               and the group move applies over GR8 a)'s three-character current extent.
      *> L4ALPH=[125 ] The same non-zero extent into a four-character alphanumeric receiver - GR4's
      *>               "alphanumeric to alphanumeric elementary move", left-justified and space-filled
      *>               (14.6.8.3). Without L3/L4 an implementation that always substituted SPACE would pass.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB896ZLGRP85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N               PIC 9 VALUE 0.
       01 ZG.
          05 ZE           PIC 9 OCCURS 0 TO 5 TIMES DEPENDING ON N.
       01 R-NUM           PIC 9(3) VALUE 987.
       01 R-EDIT          PIC ZZ9.
       01 R-ALPH          PIC X(4) VALUE "ABCD".
       01 C-NUM           PIC 9(3) VALUE 987.
       01 C-EDIT          PIC ZZ9.
       01 C-ALPH          PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
           MOVE 3 TO N
           MOVE 1 TO ZE(1)
           MOVE 2 TO ZE(2)
           MOVE 5 TO ZE(3)

      *> ---- L1: the group is a zero-length item (8.5.4 item 1)
           MOVE 0 TO N
           MOVE ZG TO R-NUM
           MOVE ZG TO R-EDIT
           MOVE ZG TO R-ALPH
           DISPLAY "L1NUM=[" R-NUM "]"
           DISPLAY "L1EDIT=[" R-EDIT "]"
           DISPLAY "L1ALPH=[" R-ALPH "]"

      *> ---- L2: the written zero-length literal GR1 says it is AS IF
           MOVE "" TO C-NUM
           MOVE "" TO C-EDIT
           MOVE "" TO C-ALPH
           IF R-NUM = C-NUM AND R-EDIT = C-EDIT AND R-ALPH = C-ALPH
              DISPLAY "L2CONTROL=SAME"
           ELSE
              DISPLAY "L2CONTROL=DIFFERENT"
           END-IF

      *> ---- L3/L4: the complement - a non-zero extent is still a group move
           MOVE 3 TO N
           MOVE ZG TO R-NUM
           MOVE ZG TO R-ALPH
           DISPLAY "L3NUM=" R-NUM
           DISPLAY "L4ALPH=[" R-ALPH "]"
           GOBACK.
END PROGRAM PB896ZLGRP85.
*>--- test
*> id: pb1167_any_length_returning_zero_length
*> rules: [GR-8.5.4-3, GR-13.18.2.4-1, GR-14.8.3.3-L3.5]
*> accept: [2014]
*> portable: unverified
*>---
      *> kb/Work PB1167 -- ISO 13.18.2.4 GR1 a): the subject of the ANY LENGTH clause is "a zero-length item when
      *> the corresponding argument or returning item of the activating runtime element is a zero-length item"
      *> (cite.py --check 13.18.2.4 "a zero-length item when the corresponding argument or returning item of
      *> the activating runtime element is a zero-length item" -> OK 13.18.2.4 1) a)); 8.5.4 item 3 (cite.py
      *> --check 8.5.4 "A data item defined with the ANY LENGTH clause corresponding to an argument or
      *> returning item that is a zero-length item" -> OK 8.5.4 3)) says the same of the item.
      *> NFIX's ANY LENGTH formal AL is bound to a zero-length literal, so AL is zero-length (AL0=0).  NFIX then
      *> CALLs NRET RETURNING AL, so NRET's ANY LENGTH RETURNING item R corresponds to a zero-length returning
      *> item: it is zero-length too (NRETLEN=0), a MOVE into a zero-length alphanumeric receiver keeps nothing
      *> (14.6.8.5 "truncation to the right"), so it is still zero-length (NRETLEN2=0), and the delivery leaves AL
      *> zero-length (AL1=0).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1167Z.
       PROCEDURE DIVISION.
       MAIN.
           CALL "NFIX" AS NESTED USING BY CONTENT "".
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NFIX.
       DATA DIVISION.
       LINKAGE SECTION.
       01 AL PIC X ANY LENGTH.
       PROCEDURE DIVISION USING AL.
           DISPLAY "AL0=" FUNCTION LENGTH(AL).
           CALL "NRET" AS NESTED RETURNING AL.
           DISPLAY "AL1=" FUNCTION LENGTH(AL).
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NRET.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X ANY LENGTH.
       PROCEDURE DIVISION RETURNING R.
           DISPLAY "NRETLEN=" FUNCTION LENGTH(R).
           MOVE "ZYXWVUTS" TO R.
           DISPLAY "NRETLEN2=" FUNCTION LENGTH(R).
           GOBACK.
       END PROGRAM NRET.
       END PROGRAM NFIX.
       END PROGRAM PB1167Z.
*>--- test
*> id: ca7_class_zero_length
*> rules: [GR-8.5.4-4, GR-8.8.4.4.4-1]
*> accept: [2014]
*> portable: unverified
*>---
      *> CA7 (CONFORMANCE-FIX-QUEUE): a class condition (ALPHABETIC/-UPPER/-LOWER, a user class-name, NUMERIC,
      *> BOOLEAN) on a ZERO-LENGTH operand is FALSE without the word NOT (ISO 8.8.4.4.4 GR1); NOT reverses it (GR2).
      *> After MOVE "" the dynamic-length WS-D has current length 0, so IS ALPHABETIC is false -> ELSE -> NOTALPHA.
      *> Pre-fix CobolClass.IsAlphabetic("") returned true (the empty char loop fell through) -> THEN -> ALPHA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLSZERO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-D PIC X DYNAMIC LENGTH.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "" TO WS-D
           IF WS-D IS ALPHABETIC
               DISPLAY "ALPHA"
           ELSE
               DISPLAY "NOTALPHA"
           END-IF
           IF WS-D IS NOT ALPHABETIC
               DISPLAY "NOT-ALPHA-TRUE"
           END-IF
           GOBACK.
END PROGRAM CLSZERO.
*>--- test
*> id: pb1409_read_into_zero_length_record_takes_the_literal_substitution
*> rules: [GR-8.5.4-5]
*> accept: [2023]
*> portable: unverified
*>---
      *> PB1409 - ISO 14.9.25.4 GR1 + 8.5.4 item 5: a logical record of a variable-length file
      *>   (RECORD CONTAINS 0 TO 10) whose current length is zero IS a zero-length item, so
      *>   READ INTO acts as MOVE of a zero-length LITERAL: an elementary move, and the SPACE
      *>   substituted for it EDITS into PIC XX/XX ("  /  "). The route only knew field senders, so
      *>   READ INTO stored five raw spaces. A 3-character record is a GROUP move (no editing,
      *>   GR4) and a zero-occurrence group sender still takes the same substitution (line 3).
      *>   cite.py: OK 14.9.25.4 1), OK 8.5.4 5)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1409G.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb1409g.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F RECORD CONTAINS 0 TO 10 CHARACTERS.
       01 FR0.
           05 FR0E PIC X OCCURS 0 TO 10 DEPENDING ON K.
       WORKING-STORAGE SECTION.
       01 K  PIC 99 VALUE 0.
       01 WE PIC XX/XX VALUE "ABCDE".
       PROCEDURE DIVISION.
           OPEN OUTPUT F
           WRITE FR0
           MOVE 3 TO K
           MOVE "ABC" TO FR0
           WRITE FR0
           CLOSE F
           OPEN INPUT F
           READ F INTO WE
           DISPLAY "1[" WE "]"
           READ F INTO WE
           DISPLAY "2[" WE "]"
           CLOSE F
           MOVE 0 TO K
           MOVE "ABCDE" TO WE
           MOVE FR0 TO WE
           DISPLAY "3[" WE "]"
           GOBACK.
END PROGRAM PB1409G.
*>--- test
*> id: pb721_zero_length_record
*> rules: [GR-8.5.4-5, SR-13.18.43.3-4, SR-13.18.43.3-5, SR-13.18.43.3-7, SR-13.18.43.3-8, GR-13.18.43.4-11, GR-13.18.43.4-13, GR-13.18.43.4-15]
*> accept: [2002, 2023]
*> portable: unverified
*>---
      *> ISO/IEC 1989:2023 Annex A.3 item 43): "The capabilities of specifying a
      *> zero-length record for relative and sequential files, and of reading and
      *> writing such records, are dependent on the capabilities of the processor."
      *> WiseOwl COBOL PROVIDES the capability, on BOTH organizations the item names
      *> (docs/CONFORMANCE.md section 2 row 43) - so this golden exercises a sequential
      *> file AND a relative one, because a sequential-only witness would claim more
      *> than it proves.
      *>
      *> The clause that makes a zero MINIMUM legal is a SYNTAX rule, not a general
      *> rule: 13.18.43.3 SR7, "Integer-2 shall be greater than or equal to zero." That
      *> is the express override 5.5 rule 1 contemplates - "When the term 'integer-n'
      *> ... is used in a general format and associated rules, it refers to a
      *> fixed-point integer literal that shall be unsigned and nonzero unless
      *> OTHERWISE SPECIFIED IN THE ASSOCIATED RULES" - so RECORD IS VARYING IN SIZE
      *> FROM 0 is legal COBOL and shall draw no diagnostic. 8.5.4 item 5 confirms the
      *> zero is a real zero-length item rather than a degenerate spelling: a logical
      *> record "specified using the variable-length ... format of the RECORD clause in
      *> which the number of characters positions is zero" is one of the enumerated
      *> zero-length items.
      *>
      *> EXPECTED VALUES, derived from the standard:
      *>  - W=00 / WR=00: 13.18.43.4 GR13 a) makes the written record length the content
      *>    of data-name-1 (here 0), and GR14 a) sets EC-I-O-LOGIC-ERROR only when that
      *>    length is LESS THAN integer-2 or greater than integer-3. 0 is not less than
      *>    0, so the WRITE is successful and 9.1.13.2's '00' is the status.
      *>  - LEN=0000: GR15 - "after the successful execution of a READ ... the contents
      *>    of the data item referenced by data-name-1 will indicate the number of bytes
      *>    in the record just read." The record just read has zero bytes.
      *>  - Z=[          ] (ten SPACES), NOT the ten hyphens WS-Z held before the READ:
      *>    GR16's closing sentence makes the sending operand of the implicit MOVE a
      *>    zero-length item - "If the number of bytes determined as above is zero, the
      *>    record is a zero-length item" - and 14.9.25.4 GR1 then says "If identifier-1
      *>    is a zero-length item, it is as if literal-1 were specified as a zero-length
      *>    literal." GR2 finishes it: "If literal-1 is an alphanumeric or national
      *>    zero-length literal and the receiving operand is other than a dynamic-length
      *>    elementary item, literal-1 is treated as if it were the figurative constant
      *>    SPACE." WS-Z is a fixed PIC X(10), so it becomes ten spaces - the standard
      *>    names this result outright, it is not a fill-rule inference.
      *>    The hyphens are there to prove the move happened -
      *>    a receiver left untouched would be the other, wrong answer, and a receiver
      *>    pre-set to spaces could not tell the two apart.
      *>
      *> THE FORMAT 3 ARM IS SR8's, AND IT IS A DIFFERENT FACT. 13.18.43.3 SR8 -
      *> "Integer-4 shall be greater than or equal to zero" - is SR7's twin over the
      *> RECORD CONTAINS integer-4 TO integer-5 clause, and it lifts the same 5.5
      *> rule 1 nonzero default. What it buys is the ACCEPTANCE of a zero integer-4,
      *> not a zero-length record: Format 3 has no DEPENDING register, so 13.18.43.4
      *> GR13 b) fixes the written length at "the number of bytes in the record" and
      *> GR18 says "the size of each record is completely defined in the record
      *> description entry". F3 therefore writes and reads its full 20 bytes; the
      *> observable under test is that the clause COMPILES and the file round-trips.
      *> kb/Work PB721.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB721-ZERO-LEN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQ ASSIGN TO "pb721zlr-sq.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-ST.
           SELECT RL ASSIGN TO "pb721zlr-rl.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS WS-RK
               FILE STATUS IS WS-ST.
           SELECT F3 ASSIGN TO "pb721zlr-f3.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  SQ RECORD IS VARYING IN SIZE FROM 0 TO 20 CHARACTERS
               DEPENDING ON WS-LEN.
       01  SQ-REC PIC X(20).
       FD  RL RECORD IS VARYING IN SIZE FROM 0 TO 20 CHARACTERS
               DEPENDING ON WS-LEN.
       01  RL-REC PIC X(20).
       FD  F3 RECORD CONTAINS 0 TO 20 CHARACTERS.
       01  F3-REC PIC X(20).
       WORKING-STORAGE SECTION.
       01  WS-ST  PIC XX.
       01  WS-RK  PIC 9(4) VALUE 0.
       01  WS-LEN PIC 9(4) VALUE 0.
       01  WS-Z   PIC X(10) VALUE ALL "-".
       PROCEDURE DIVISION.
       MAIN.
           MOVE ALL "-" TO WS-Z
           MOVE 0 TO WS-LEN
           MOVE SPACES TO SQ-REC
           OPEN OUTPUT SQ
           WRITE SQ-REC
           DISPLAY "SQ W=" WS-ST
           CLOSE SQ
           MOVE 99 TO WS-LEN
           OPEN INPUT SQ
           READ SQ INTO WS-Z
               AT END DISPLAY "SQ ATEND"
           END-READ
           DISPLAY "SQ R=" WS-ST " LEN=" WS-LEN
           DISPLAY "SQ Z=[" WS-Z "]"
           CLOSE SQ

           MOVE ALL "-" TO WS-Z
           MOVE 0 TO WS-LEN
           MOVE SPACES TO RL-REC
           OPEN OUTPUT RL
           WRITE RL-REC
           DISPLAY "RL W=" WS-ST
           CLOSE RL
           MOVE 99 TO WS-LEN
           OPEN INPUT RL
           READ RL INTO WS-Z
               AT END DISPLAY "RL ATEND"
           END-READ
           DISPLAY "RL R=" WS-ST " LEN=" WS-LEN
           DISPLAY "RL Z=[" WS-Z "]"
           CLOSE RL

           MOVE "HELLO" TO F3-REC
           OPEN OUTPUT F3
           WRITE F3-REC
           DISPLAY "F3 W=" WS-ST
           CLOSE F3
           MOVE SPACES TO F3-REC
           OPEN INPUT F3
           READ F3 AT END DISPLAY "F3 ATEND" END-READ
           DISPLAY "F3 R=" WS-ST " [" F3-REC "]"
           CLOSE F3
           GOBACK.
END PROGRAM PB721-ZERO-LEN.
*>--- test
*> id: pb425_zero_length_sender_shapes
*> rules: [GR-8.5.4-6, GR-8.5.4-9, GR-14.9.25.4-1, GR-14.9.25.4-2, GR-14.9.25.4-3]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO/IEC 1989:2023 §2023:14.9.25.4 GR1's zero-length-ITEM clause, asked of the two sending shapes whose
      *> LENGTH is not a stable field read (kb/Work PB425). GR1 is CONDITIONAL — "If identifier-1 IS a
      *> zero-length item, it is as if literal-1 were specified as a zero-length literal" — and §2023:8.5.4's
      *> enumeration makes both of these shapes conditional in turn, which is what this program measures.
      *>
      *> (1) §2023:8.5.4 GR9: "A reference-modified data item that has resolved to a length of zero, when that
      *>     has been permitted by use of the compiler directive REF-MOD-ZERO-LENGTH."  The trailing qualifier
      *>     IS the rule: outside such a region §2023:7.3.23.3 GR1 raises EC-BOUND-REF-MOD instead of producing a
      *>     zero-length item.  Inside one, W-S(1:0) is a zero-length item, so GR1 hands it to GR2 ("literal-1
      *>     is treated as if it were the figurative constant SPACE") and the PIC 9(3) receiver takes the
      *>     space fill §2023:8.3.3.6.4 GR2 sizes from it — the same three characters MOVE SPACE deposits, NOT the
      *>     zero an empty sender would decode to.  RM-ZL=[   ].
      *>     The SAME reference modification at a non-zero length is an ordinary alphanumeric-to-numeric
      *>     elementary move (§2023:14.9.25.4 GR5 / Table 16): W-S(1:2) is "12", moved as an unsigned integer and
      *>     right-aligned in PIC 9(3) by §2023:14.6.8.2.  RM-NZ=[012].
      *>
      *> (2) §2023:8.5.4 GR6: "An intrinsic function that returns a zero-length value."  A NUMERIC returned
      *>     value never is one — §2023:15.4 puts it in "a temporary elementary data item" whose characteristics
      *>     §2023:15.4.1 leaves to the implementor, and a number always has at least one digit position — so a
      *>     numeric function-identifier sender is outside GR1's antecedent entirely and nothing about it is
      *>     frozen or re-described.  FUNCTION NUMVAL of "0.123456789012345" therefore reaches PIC 9V9(15)
      *>     whole: FN-NUM=[0123456789012345].
      *>     A CHARACTER-category function can be a zero-length item, and FUNCTION TRIM of an all-space
      *>     argument is one by §2023:15.96.4 RV4 ("If argument-1 contains only characters that are argument-2,
      *>     spaces if argument-2 is not specified ... the returned value is of length zero"), so it takes
      *>     GR1's route to GR2's SPACE fill exactly as the ref-mod arm does.  FN-ZL=[   ].
      *>
      *> The edition is 2023 because the REF-MOD-ZERO-LENGTH directive is a COBOL-2023 addition (§2023:7.3.23,
      *> Annex E.3.3 item 23) and is what makes §2023:8.5.4 GR9 reachable at all; its below-2023 rejection
      *> (COBOL0900) is the version matrix's own `ref-mod-zero-length-2023` construct row.  The RULE does
      *> not otherwise differ by edition, and the 2014 half of it is pb425_zero_length_item_move.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB425-ZERO-LEN-SENDER-SHAPES.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-S     PIC X(4)   VALUE "1234".
       01 W-BLANK PIC X(4)   VALUE "    ".
       01 W-ZERO  PIC 9      VALUE 0.
       01 W-TWO   PIC 9      VALUE 2.
       01 R-NUM   PIC 9(3).
       01 R-FRAC  PIC 9V9(15).
       PROCEDURE DIVISION.
       MAIN.
      *> ── (1) §2023:8.5.4 GR9 — the ref-mod arm, inside the directive's region ──
       >>REF-MOD-ZERO-LENGTH ON
           MOVE 123 TO R-NUM.
           MOVE W-S(1:W-ZERO) TO R-NUM.
           DISPLAY "RM-ZL=[" R-NUM "]".
           MOVE 123 TO R-NUM.
           MOVE W-S(1:W-TWO) TO R-NUM.
           DISPLAY "RM-NZ=[" R-NUM "]".
       >>REF-MOD-ZERO-LENGTH OFF
      *> ── (2) §2023:8.5.4 GR6 — a NUMERIC function result is never a zero-length item ──
           MOVE FUNCTION NUMVAL("0.123456789012345") TO R-FRAC.
           DISPLAY "FN-NUM=[" R-FRAC "]".
           MOVE FUNCTION TRIM(W-BLANK) TO R-NUM.
           DISPLAY "FN-ZL=[" R-NUM "]".
           GOBACK.
END PROGRAM PB425-ZERO-LEN-SENDER-SHAPES.
*>--- test
*> id: pb35_zero_length_literal_legal_forms
*> rules: [GR-8.5.4-8]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO 15.59.3 r3 / 15.63.3 r3 / 15.71.3 r2 / 15.72.3 r2 bar a ZERO-LENGTH
      *> LITERAL from the MAX/MIN/ORD-MAX/ORD-MIN argument list (fix-queue PB35).
      *> The rejection is pinned by the negative fixture
      *> pb35-zero-length-literal-max-argument.
      *>
      *> THIS FILE IS THE OTHER HALF, AND IT IS THE ONE THAT CONSTRAINS THE FIX.
      *> A screen for "zero-length" written on the operand's WIDTH rather than on
      *> its being a LITERAL would reject most of what follows, and every one of
      *> these is conforming source. PB1 is the standing proof that this is the
      *> expensive direction to get wrong: an argument screen enforced from an
      *> unverified table turned away 12 legal corpus programs.
      *>
      *> Each clause says "zero-length LITERAL" in those words, so the test is on
      *> the literal, never on a computed or item width.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB35LEGALZL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R  PIC X(6).
       01 N  PIC 9(4).
       01 A  PIC X(2) VALUE "AB".
       01 B  PIC X(2) VALUE "ZZ".
       01 NM PIC 9(3) VALUE 7.
       PROCEDURE DIVISION.
       MAIN.
      *> 1 — ordinary non-empty literals, the shape the screen must not disturb.
           MOVE FUNCTION MAX("AB" "CD") TO R.
           DISPLAY "1=[" R "]".
      *> 2 — a FIGURATIVE constant. 15.59.3 r1 is a NEGATIVE class list and SPACE
      *> is alphanumeric by 8.3.3.6.4 GR1, so this is two alphanumeric arguments
      *> under r2. A figurative is not a literal with a length the screen can
      *> measure, and it must pass.
           MOVE FUNCTION MAX(SPACE "A") TO R.
           DISPLAY "2=[" R "]".
      *> 3-4 — ITEM operands, whose width the screen must not read: the rule is
      *> about literals, and an item is never one.
           MOVE FUNCTION MAX(A B) TO R.
           DISPLAY "3=[" R "]".
           MOVE FUNCTION MIN(A B) TO R.
           DISPLAY "4=[" R "]".
      *> 5-6 — the ORD family, which carries the same rule at a different ordinal
      *> (r2, not r3) and returns an ordinal position rather than a value.
           MOVE FUNCTION ORD-MAX("B" "A") TO N.
           DISPLAY "5=" N.
           MOVE FUNCTION ORD-MIN(A B) TO N.
           DISPLAY "6=" N.
      *> 7 — a numeric argument list: the polymorphic kind admits it, and nothing
      *> about the zero-length rule may narrow that.
           MOVE FUNCTION MAX(NM 3) TO N.
           DISPLAY "7=" N.
           GOBACK.
END PROGRAM PB35LEGALZL.
