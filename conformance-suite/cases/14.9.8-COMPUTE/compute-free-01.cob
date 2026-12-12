*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb6119-compute-no-expression
*> rules: [FMT-14.9.8.2, 1985-FMT-VI.6.8.2]
*> portable: unverified
*>---
*> kb/Work PB6119. §2023:14.9.8.2 Format 1 prints 'COMPUTE { identifier-1 [ rounded-phrase ] } ... = arithmetic-expression-1' (§1985:VI.6.8.2 the same), the
*> expression required. This COMPUTE ends at the separator period right after '='. An arithmetic expression may open with a '(', which the
*> operand-due sentence once read as a sign that an element before the period was complete. WHAT THIS PINS: the refusal names the COMPUTE statement and the operand it still needs (COBOL5506, 'ends the COMPUTE
*> statement where an operand is still due'), not the bare COBOL0001 "cannot parse construct near '.'". The case fails if the bare error returns.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6119C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9.
       01  I PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE N =.
           STOP RUN.
*>--- test
*> id: arithmetic_standard_decimal
*> rules: [GR-14.9.8.4-1]
*> accept: [2014]
*> portable: unverified
*>---
      *> ISO 8.8.1.4 - ARITHMETIC IS STANDARD-DECIMAL (COBOL-2014, the OPTIONS paragraph): intermediate results
      *> use the standard DECIMAL intermediate data item, so 2 / 7 * 7 keeps full decimal precision = 2.00000
      *> (NOT the native form where 2/7 is clipped to the receiver scale before the * 7). Introduced 2014
      *> (COBOL0804 below 2014). Companion to options_paragraph (ARITHMETIC IS STANDARD) — P3 step 9 seed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ARITHSD.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9V9(5).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "ASDOK".
           COMPUTE W = 2 / 7 * 7.
           DISPLAY "W=" W.
           GOBACK.
END PROGRAM ARITHSD.
*>--- test
*> id: ca5b_prohibited_multi_receiver_size_error
*> rules: [GR-14.9.8.4-2, FMT-14.9.8.2]
*> accept: [2014]
*> portable: unverified
*>---
      *> CA5 (CONFORMANCE-FIX-QUEUE) part B (mirror bug): a genuine PROHIBITED violation on the OUTERMOST division
      *> of a MULTI-receiver COMPUTE must be caught (ISO 14.7.4.3 GR7). 10 / 3 = 3.333... is inexact at the scale-2
      *> receivers, so ROUNDED MODE IS PROHIBITED raises EC-SIZE-TRUNCATION and leaves each receiver UNCHANGED
      *> (14.7.5 storing rule 2 / 14.7.4.3 r7). NB ROUNDED attaches per-resultant (14.9.8), so BOTH resultants carry
      *> their own PROHIBITED phrase here. Pre-fix the multi-receiver RHS was truncated to the receiver scale, so the
      *> per-store PROHIBITED check saw an identity rescale (no inexactness), MISSED the violation, and stored 3.33.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CA5B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 99V99 VALUE 0.
       01 Y PIC 99V99 VALUE 0.
       PROCEDURE DIVISION.
           COMPUTE X ROUNDED MODE IS PROHIBITED
                   Y ROUNDED MODE IS PROHIBITED = 10 / 3
               ON SIZE ERROR DISPLAY "SIZE-ERROR"
               NOT ON SIZE ERROR DISPLAY "OK".
           DISPLAY X.
           DISPLAY Y.
           GOBACK.
END PROGRAM CA5B.
*>--- test
*> id: boolean_shift_mixed
*> rules: [GR-14.9.8.4-3]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO §2023:8.8.2 rule 7b — a boolean SHIFT inherits the precedence of the operator preceding it (B-AND if
      *> none), so a shift MIXED with a binary boolean operator groups (binary-op THEN shift), left-to-right —
      *> NOT shift-first. Oracle (A=1010, B=0110): A B-AND B B-SHIFT-L 1 = (A B-AND B) shift-L1 = 0010<<1 = 0100
      *> (a shift-first mis-grouping would give A B-AND (B<<1) = 1010 B-AND 1100 = 1000); A B-OR B B-SHIFT-L 1 =
      *> (A B-OR B)<<1 = 1110<<1 = 1100; A B-SHIFT-L 1 B-AND B = (A<<1) B-AND B = 0100 B-AND 0110 = 0100.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BSHMIX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A   PIC 1(4) VALUE B"1010".
       01 B   PIC 1(4) VALUE B"0110".
       01 R   PIC 1(4).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = A B-AND B B-SHIFT-L 1.
           DISPLAY "AND-SHIFT=" R.
           COMPUTE R = A B-OR B B-SHIFT-L 1.
           DISPLAY "OR-SHIFT=" R.
           COMPUTE R = A B-SHIFT-L 1 B-AND B.
           DISPLAY "SHIFT-AND=" R.
      *> A shift whose inherited precedence (B-OR, lowest) is LOWER than a FOLLOWING operator (B-AND): the shift
      *> still binds to its LEFT operand only, and the B-AND applies to the shift's RESULT — (A B-OR B)<<1 then
      *> B-AND B = (1110<<1=1100) B-AND 0110 = 0100. A deferred-shift bug would give shiftL1((A|B)&B)=0000.
           COMPUTE R = A B-OR B B-SHIFT-L 1 B-AND B.
           DISPLAY "OR-SHIFT-AND=" R.
           GOBACK.
END PROGRAM BSHMIX.
*>--- test
*> id: pb589_bool_refmod_width
*> rules: [GR-14.9.8.4-3]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB589 - a boolean operand whose LENGTH is a run-time
      *> quantity. ISO 14.9.8.4 GR3: "The number of boolean positions in
      *> the value resulting from the evaluation of boolean-expression-1
      *> is the number of boolean positions in the largest boolean item
      *> referenced in the expression." A reference-modified operand is
      *> the unique data item of the SLICE (8.4.3.3.4 GR5), and a
      *> function-identifier references a temporary data item (8.4.3.2.4
      *> GR1) - BOOLEAN-OF-INTEGER's is argument-2 positions (15.13).
      *> The literal B"1111111" is not an item, so it never widens the
      *> value; the receiver R8 then zero-fills on the right (14.6.8.6).
      *> L1 - literal length (the control): slice 3 -> 111 -> 11100000.
      *> L2 - B8(1:N), N = 3: the same slice, length a data-name. Before
      *>      the fix the width was B8's FULL 8 -> 11111110.
      *> L3 - B8(K:), K = 6: the to-the-end slice is positions 6-8 = 3.
      *> L4 - B8(1:M) B-OR B2, M = 1: the largest item is B2 (2), not
      *>      the slice (1) and not B8 (8) -> 11000000.
      *> L5 - BOOLEAN-OF-INTEGER(3, W), W = 2 -> B"11" (2 positions); the
      *>      literal operand is 7 wide, the item is 2 -> 11000000 (before
      *>      the fix a run-time argument-2 counted as NO item: 11000010).
      *> L6 - the literal-argument control of L5 -> 11000000.
      *> S1 - 8.8.4.3.3 SR1 ("shall reference only boolean items of
      *>      length 1") cannot be decided at compile time for BX(1:M) or
      *>      BX(2:M); M = 1 makes both conforming, so they compile and
      *>      evaluate to BX's positions 1 (1) and 2 (0). Before the fix
      *>      they were REJECTED as 8-position operands (COBOL1511).
      *> E1 - 14.9.13.3 SR6 a): the same slice facing TRUE is a
      *>      one-boolean-character condition -> WHEN taken.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB589RMW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B8 PIC 1(8) USAGE BIT VALUE B"00000000".
       01 B2 PIC 1(2) USAGE BIT VALUE B"00".
       01 BX PIC 1(8) USAGE BIT VALUE B"10000000".
       01 R8 PIC 1(8) USAGE BIT.
       01 N  PIC 9 VALUE 3.
       01 K  PIC 9 VALUE 6.
       01 M  PIC 9 VALUE 1.
       01 W  PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R8 = B8(1:3) B-OR B"1111111"
           DISPLAY "L1=[" R8 "]"
           COMPUTE R8 = B8(1:N) B-OR B"1111111"
           DISPLAY "L2=[" R8 "]"
           COMPUTE R8 = B8(K:) B-OR B"1111111"
           DISPLAY "L3=[" R8 "]"
           COMPUTE R8 = B8(1:M) B-OR B2 B-OR B"1111111"
           DISPLAY "L4=[" R8 "]"
           COMPUTE R8 = FUNCTION BOOLEAN-OF-INTEGER(3, W)
                        B-OR B"0000001"
           DISPLAY "L5=[" R8 "]"
           COMPUTE R8 = FUNCTION BOOLEAN-OF-INTEGER(3, 2)
                        B-OR B"0000001"
           DISPLAY "L6=[" R8 "]"
           IF BX(1:M)
              DISPLAY "S1A=TRUE"
           ELSE
              DISPLAY "S1A=FALSE"
           END-IF
           IF BX(2:M)
              DISPLAY "S1B=TRUE"
           ELSE
              DISPLAY "S1B=FALSE"
           END-IF
           EVALUATE TRUE
              WHEN BX(1:M)
                 DISPLAY "E1=WHEN"
              WHEN OTHER
                 DISPLAY "E1=OTHER"
           END-EVALUATE
           GOBACK.
END PROGRAM PB589RMW.
*>--- test
*> id: pb589_call_content_bool_width
*> rules: [GR-14.9.8.4-3]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB589 - the CALL arm of the one boolean width. A BY
      *> CONTENT boolean-expression-1 (14.9.4.2 Format 2) crosses as a
      *> value whose length is the largest boolean ITEM referenced (8.8.2
      *> rule 10, the width 14.9.8.4 GR3 states for COMPUTE). The ANY
      *> LENGTH formal takes the argument's length (13.18.2.4 GR1b), so
      *> it SHOWS the width. B8(1:N) with N = 3 is a 3-position item
      *> (8.4.3.3.4 GR5); B"1111111" is a literal and adds none:
      *> C1 = [111] LEN 3 (before the fix: B8's full 8 -> 11111110).
      *> C2 - the literal-length control, B8(1:3): the same [111] LEN 3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB589CCW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B8 PIC 1(8) USAGE BIT VALUE B"00000000".
       01 N  PIC 9 VALUE 3.
       PROCEDURE DIVISION.
       MAIN.
           CALL "PB589CS" AS NESTED
                USING BY CONTENT B8(1:N) B-OR B"1111111"
           CALL "PB589CS" AS NESTED
                USING BY CONTENT B8(1:3) B-OR B"1111111"
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB589CS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 AL PIC 1 ANY LENGTH.
       PROCEDURE DIVISION USING BY REFERENCE AL.
       S1.
           DISPLAY "C=[" AL "] LEN=" FUNCTION LENGTH(AL)
           GOBACK.
       END PROGRAM PB589CS.
       END PROGRAM PB589CCW.
*>--- test
*> id: pb3565-compute-boolean-function-below-2002
*> rules: [GR-14.9.8.4-3, GR-15.2-2]
*> portable: unverified
*>---
      *> kb/Work PB3565 - the negative below the introducing edition of
      *> pb3565_compute_boolean_sole_identifier. ISO 15.2 2) boolean
      *> functions, and the function BOOLEAN-OF-INTEGER, belong to the 2002
      *> standard; at COBOL-85 the program is refused (the intrinsic's
      *> introduction, COBOL1502, and the boolean item's, COBOL0900).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3565B85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B8 USAGE BIT PICTURE 1(8).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE B8 = FUNCTION BOOLEAN-OF-INTEGER(5, 8)
           DISPLAY B8
           STOP RUN.
*>--- test
*> id: pb3565-compute-boolean-receiver-numeric-function
*> rules: [GR-14.9.8.4-3, SR-8.8.2-1]
*> portable: unverified
*>---
      *> kb/Work PB3565 - the other side of the sole-function rule: only a
      *> function of class boolean is a boolean expression. FUNCTION LENGTH
      *> is an integer function (ISO 15.2 5), so a boolean COMPUTE receiver
      *> may not take it as its whole boolean-expression-1 (ISO 8.8.2: a
      *> boolean expression begins with an identifier that references a
      *> boolean data item, a boolean literal, ...); COBOL1511.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3565NF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B8 USAGE BIT PICTURE 1(8).
       01 X8 PIC X(8).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE B8 = FUNCTION LENGTH(X8)
           STOP RUN.
*>--- test
*> id: pb3565_compute_boolean_sole_identifier
*> rules: [GR-14.9.8.4-3, SR-8.8.2-1, GR-8.4.3.2.4-1, GR-15.2-2, RV-15.13.4-1, GR-13.10.4-1, FMT-14.9.8.2]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB3565 - COMPUTE Format 2 whose boolean-expression-1 is a
      *> SOLE identifier that is not a bare data-name.
      *> ISO 8.8.2: a boolean expression may be "an identifier referencing a
      *> boolean data item" and "a boolean expression enclosed in
      *> parentheses". ISO 15.2 2): "Boolean functions. These are of the
      *> class and category boolean. Boolean functions have an implicit
      *> usage bit." ISO 8.4.3.2.4 1): "A function-identifier references a
      *> temporary data item whose value is determined when the function is
      *> referenced at runtime" - so a boolean function-identifier, an
      *> intrinsic or a user-defined one, IS an identifier referencing a
      *> boolean data item. ISO 13.10.4 1): a constant-name is "as if
      *> literal-1 ... were written where constant-name-1 is written", so a
      *> boolean constant-name is the boolean literal it stands for.
      *> ISO 14.9.8.4 3): the value stored has "the number of boolean
      *> positions in the largest boolean item referenced in the
      *> expression", and 14.6.8.6 stores it left-aligned, zero-filled on
      *> the right, into each receiver.
      *> The statement parses as Format 1 (a sole identifier predicts the
      *> arithmetic alternative) and the binder re-routes it to Format 2;
      *> the re-route used to recognize an unparenthesized DATA reference
      *> only, so each leg below but the control was refused (COBOL1511).
      *> C0 - control: a sole boolean item, the one form the re-route knew.
      *> F1 - BOOLEAN-OF-INTEGER(5, 8): 5 is 101 in eight positions.
      *> F2 - the same function in parentheses: 3 is 00000011.
      *> F3 - BOOLEAN-OF-INTEGER(3, 2): a two-position item holds 11, and
      *>      GR3's width is that item's two positions, so the eight-position
      *>      receiver takes 11 and zero-fills right: 11000000.
      *> F4 - two receivers: 9 is 00001001 in both (Format 2 takes several).
      *> U1 - a user-defined function RETURNING a boolean item: the
      *>      temporary takes the RETURNING item's description, class and
      *>      category (8.4.3.2.4 1), so the function returns 00001010.
      *> U2 - the same user-defined function in parentheses.
      *> P1 - a parenthesized boolean item (C8 holds 00001111).
      *> K1 - a boolean constant-name (KB stands for B"00110011").
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB3565UBIT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9.
       01 L-R PIC 1(8).
       PROCEDURE DIVISION USING L-X RETURNING L-R.
       MAIN.
           MOVE B"00001010" TO L-R
           GOBACK.
       END FUNCTION PB3565UBIT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3565SOLE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB3565UBIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B8 USAGE BIT PICTURE 1(8).
       01 D8 USAGE BIT PICTURE 1(8).
       01 C8 USAGE BIT PICTURE 1(8) VALUE B"00001111".
       01 U8 PIC 1(8).
       01 KB CONSTANT AS B"00110011".
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE B8 = C8
           DISPLAY "C0=" B8
           COMPUTE B8 = FUNCTION BOOLEAN-OF-INTEGER(5, 8)
           DISPLAY "F1=" B8
           COMPUTE B8 = (FUNCTION BOOLEAN-OF-INTEGER(3, 8))
           DISPLAY "F2=" B8
           COMPUTE B8 = FUNCTION BOOLEAN-OF-INTEGER(3, 2)
           DISPLAY "F3=" B8
           COMPUTE B8 D8 = FUNCTION BOOLEAN-OF-INTEGER(9, 8)
           DISPLAY "F4=" B8 "," D8
           COMPUTE U8 = FUNCTION PB3565UBIT(3)
           DISPLAY "U1=" U8
           COMPUTE U8 = (FUNCTION PB3565UBIT(3))
           DISPLAY "U2=" U8
           COMPUTE B8 = (C8)
           DISPLAY "P1=" B8
           COMPUTE B8 = KB
           DISPLAY "K1=" B8
           GOBACK.
       END PROGRAM PB3565SOLE.
*>--- test
*> id: pb3565-compute-numeric-receiver-boolean-function
*> rules: [SR-14.9.8.3-2]
*> portable: unverified
*>---
      *> kb/Work PB3565 - a sole boolean function-identifier is a boolean
      *> expression (ISO 8.8.2; 15.2 2), so the statement is COMPUTE Format
      *> 2, whose receiver "shall reference an elementary boolean data item"
      *> (ISO 14.9.8.3 SR2). The numeric receiver N is refused (COBOL1511),
      *> never stored into; Format 1 admits no boolean operand either
      *> (8.8.1.1), so there is no reading that accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3565NR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE N = FUNCTION BOOLEAN-OF-INTEGER(5, 8)
           STOP RUN.
