      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb157_compute_sdidi_sole
      *> rules: [GR-14.9.8.4-1]
      *> accept: [2014]
      *> portable: unverified
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB157SD.
      *> kb/Work PB157 - 14.9.8.4 GR1a under ARITHMETIC IS
      *> STANDARD-DECIMAL: a SOLE fixed-point data item or literal as
      *> arithmetic-expression-1 evaluates to its EXACT algebraic value
      *> - "rounding, truncation, and decimal point alignment
      *> specifications do not apply to the production of that exact
      *> algebraic value" - so 2.25 must reach the ROUNDED store intact
      *> and round to 2.3 (14.7.4's default NEAREST-AWAY-FROM-ZERO). A
      *> production-side alignment to the receiver's scale would answer
      *> 2.2 for both legs.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9V99 VALUE 2.25.
       01 X PIC 9V9.
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE X ROUNDED = W
           DISPLAY "X1=" X
           COMPUTE X ROUNDED = 2.25
           DISPLAY "X2=" X
           GOBACK.
       END PROGRAM PB157SD.
      *>--- test
      *> id: compute-multi-receiver-size-error
      *> rules: [GR-14.9.8.4-2]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> ISO 14.9.8.4 GR 2: the value is stored "in conformance with
      *> the specifications in ... 14.7.5, SIZE ERROR phrase and size
      *> error condition, into each data item referenced by
      *> identifier-1". 14.7.5, SIZE ERROR phrase specified, rule 2:
      *> "If the absolute value of the result of the arithmetic
      *> operation exceeds the maximum value allowed for any resultant
      *> identifier, the content of that resultant identifier is not
      *> changed ... The values of resultant identifiers for which the
      *> size error condition did not occur are the same as they would
      *> have been if the size error condition had not existed";
      *> rule 3: control then goes to the SIZE ERROR imperative.
      *> So 124 leaves R-SMALL (PIC 99) at 7 and stores 124 in R-LARGE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CSCMRSE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R-SMALL PIC 99 VALUE 7.
       01 R-LARGE PIC 9(4) VALUE 0.
       01 E-SMALL PIC Z9.
       01 E-LARGE PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R-SMALL R-LARGE = 123 + 1
               ON SIZE ERROR DISPLAY "SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "NO SIZE ERROR"
           END-COMPUTE
           MOVE R-SMALL TO E-SMALL
           MOVE R-LARGE TO E-LARGE
           DISPLAY "R-SMALL=" E-SMALL
           DISPLAY "R-LARGE=" E-LARGE
           EXIT PROGRAM.
       END PROGRAM CSCMRSE.
      *>--- test
      *> id: float_edited
      *> rules: [GR-14.9.8.4-2]
      *> accept: [2002]
      *> portable: unverified
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FLTEDT.
      *> a float (COMP-2) source edited into a numeric-edited receiver,
      *> by MOVE and by COMPUTE (ISO §2023:14.9.25.4 GR5 / §2023:14.7.7). D16 review.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-F USAGE COMP-2.
       01 WS-E PIC ZZ9.99.
       PROCEDURE DIVISION.
       MAIN.
           MOVE 123.45 TO WS-F.
           MOVE WS-F TO WS-E.
           DISPLAY "E=" WS-E.
           COMPUTE WS-E = WS-F + 1.
           DISPLAY "E2=" WS-E.
           GOBACK.
       END PROGRAM FLTEDT.
      *>--- test
      *> id: pb157_compute_multi_sizeerr
      *> rules: [GR-14.9.8.4-2]
      *> accept: [85, 2002, 2014, 2023]
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB157MS.
      *> kb/Work PB157 - 14.9.8.4 GR2 via 14.7.5's storing rule: ONE
      *> value stored into EACH receiver left-to-right; a receiver whose
      *> store overflows is left UNCHANGED while the others take the
      *> value, and the ON SIZE ERROR imperative runs ONCE after the
      *> stores. The only prior multi-receiver size-error golden (ca5b)
      *> failed BOTH receivers, so the MIXED direction - the partial
      *> commit - had never been observed.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BIG PIC 9(6) VALUE 0.
       01 SML PIC 9(2) VALUE 99.
       01  BIG-E PIC ZZZZZ9.
       01  SML-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE BIG SML = 123456
               ON SIZE ERROR DISPLAY "SE"
               NOT ON SIZE ERROR DISPLAY "OK"
           END-COMPUTE
           MOVE BIG TO BIG-E
           MOVE SML TO SML-E
           DISPLAY "BIG=" BIG-E " SML=" SML-E
           EXIT PROGRAM.
       END PROGRAM PB157MS.
      *>--- test
      *> id: pb6374-compute-bool-all-refmod-at-85
      *> rules: [GR-14.9.8.4-3]
      *>---
      *> kb/Work PB6374 - the refusal below the introducing edition of
      *> pb6374_compute_bool_all_refmod: COBOL-85 has no boolean data item
      *> and no boolean-compute statement (both COBOL-2002's), so the
      *> program is refused at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6374R85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B PIC 1(8) USAGE BIT VALUE B"00000000".
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE B(1:8) = B-NOT ZERO
           STOP RUN.
      *>--- test
      *> id: pb6374_compute_bool_all_refmod
      *> rules: [GR-14.9.8.4-3, GR-8.3.3.6.4-2]
      *> accept: [2002]
      *>---
      *> kb/Work PB6374 - a positionless boolean value (B-NOT ZERO) stored
      *> by COMPUTE Format 2 fills EVERY position of its receiver, the
      *> whole item and a reference-modified slice alike. §2023:14.9.8.4:
      *> "The execution of a boolean-compute statement consists of the
      *> determination of a boolean value and the subsequent storing of
      *> that boolean value"; the figurative constant's string "is repeated
      *> character by character until the size of the resultant string is
      *> greater than or equal to the number of character positions in the
      *> associated data item" (§2023:8.3.3.6.4 GR2), and a
      *> reference-modified receiver is its own unique data item
      *> (8.4.3.3.4 GR5).
      *> W  - COMPUTE B = B-NOT ZERO            -> 11111111 (the control)
      *> S1 - COMPUTE B(1:8) = B-NOT ZERO       -> 11111111 (before the fix
      *>      the slice took ONE position, zero-padded: 10000000)
      *> S2 - COMPUTE B(3:4) = B-NOT ZERO       -> 00111100 (before: 00100000)
      *> S3 - COMPUTE B(2:N) = B-NOT ZERO, N = 3, a run-time length
      *>                                        -> 01110000
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6374BAR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B PIC 1(8) USAGE BIT VALUE B"00000000".
       01 N PIC 9 VALUE 3.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE B = B-NOT ZERO
           IF B = B"11111111"
               DISPLAY "W OK"
           ELSE
               DISPLAY "W WRONG"
           END-IF
           MOVE B"00000000" TO B
           COMPUTE B(1:8) = B-NOT ZERO
           IF B = B"11111111"
               DISPLAY "S1 OK"
           ELSE
               DISPLAY "S1 WRONG"
           END-IF
           MOVE B"00000000" TO B
           COMPUTE B(3:4) = B-NOT ZERO
           IF B = B"00111100"
               DISPLAY "S2 OK"
           ELSE
               DISPLAY "S2 WRONG"
           END-IF
           MOVE B"00000000" TO B
           COMPUTE B(2:N) = B-NOT ZERO
           IF B = B"01110000"
               DISPLAY "S3 OK"
           ELSE
               DISPLAY "S3 WRONG"
           END-IF
           GOBACK.
       END PROGRAM PB6374BAR.
      *>--- test
      *> id: compute-alphanumeric-receiver
      *> rules: [SR-14.9.8.3-1]
      *> flag: {kind: syntax, at: [85, 2002, 2014, 2023]}
      *> control: compute-numeric-receiver
      *>---
      *> ISO 14.9.8.3 SR 1: "Identifier-1 shall reference either an
      *> elementary numeric item or an elementary numeric-edited item."
      *> R-ALPHA is alphanumeric, so the COMPUTE whose sequence number
      *> area reads << violates a syntax rule, which the warning
      *> mechanism of 4.2.2 indicates.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CSCAREC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R-ALPHA PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         COMPUTE R-ALPHA = 1 + 2
           DISPLAY "R-ALPHA=" R-ALPHA
           STOP RUN.
      *>--- test
      *> id: pb128-compute-alphanumeric-receiver
      *> rules: [SR-14.9.8.3-1]
      *> portable: unverified
      *>---
      *> ISO 14.9.8.3 SR1: COMPUTE's identifier-1 shall reference an elementary numeric or numeric-edited
      *> item. A PIC X receiver compiled clean and died in StoreArith's RUN-TIME loud before the PB128
      *> screen (4.2.2 requires a compile-time mechanism); the sending side has had DA6's screen for weeks.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB128NG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 XR PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE XR = 1
           STOP RUN.
      *>--- test
      *> id: compute-numeric-receiver
      *> rules: [SR-14.9.8.3-1, GR-14.9.8.4-1]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> The control of compute-alphanumeric-receiver: the same program
      *> with its receiver an elementary numeric item, as ISO 14.9.8.3
      *> SR 1 requires ("Identifier-1 shall reference either an
      *> elementary numeric item or an elementary numeric-edited item").
      *> GR 1: the statement determines the numeric value 3; GR 2
      *> stores it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CSCNREC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R-NUM PIC 9.
       01 E-NUM PIC Z.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R-NUM = 1 + 2
           MOVE R-NUM TO E-NUM
           DISPLAY "R-NUM=" E-NUM
           EXIT PROGRAM.
       END PROGRAM CSCNREC.
      *>--- test
      *> id: pb157_compute_bit_group
      *> rules: [SR-14.9.8.3-2, SR-14.9.8.3-3, GR-14.9.8.4-3, FMT-14.9.8.2]
      *> accept: [2002, 2023]
      *> portable: unverified
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB157CB.
      *> kb/Work PB157 - COMPUTE Format 2 over the bit-group model.
      *> 14.9.8.3 SR2 wants an ELEMENTARY boolean receiver and
      *> 13.18.29.4 GR1b makes a GROUP-USAGE BIT group exactly that
      *> (as-if PICTURE 1(m)) - the binder's raw-Pic readers REJECTED it
      *> while the sending side of the same statement accepted it.
      *> Legs: H1 - F2 direct with a bit-group receiver AND operand
      *> (GR3 width = max item positions = 6); HZ - bare figurative
      *> ZERO with a boolean receiver is LEGAL (8.8.2 lists ZERO and
      *> the ALL literal as DISJOINT operands; only the Format-6
      *> ALL B"..." falls under SR3's ban - this rejected before);
      *> H2 - the F1->F2 reroute on a sole bit-group reference; M1/M2 -
      *> multi-target Format 2 with END-COMPUTE (never once written);
      *> B3/B8 - a 6-position value truncates right into 1(3) and
      *> zero-fills into 1(8) per 14.6.8.6; W8 - the DISCRIMINATING
      *> mixed-width leg: A3 right-zero-extends to 6 (8.8.2 rule 9),
      *> the GR3 width is the LARGEST ITEM (6, the bit group) - a
      *> Gr3Width that counted the group as 0 resized to 3 and answered
      *> 11000000; AZ - ALL ZERO is Format 1's OPTIONAL-ALL figurative
      *> ZERO (8.3.3.6.2), never the ALL literal; NZ - B-NOT ZERO folds
      *> positionless all-ones and replicates to the receiver width
      *> (8.3.3.6.4 GR2); ZB - ZERO as ONE operand of a binary op is
      *> legal (8.8.2 rule 4 bars only BOTH being ALL literals).
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G GROUP-USAGE BIT.
          05 GA PIC 1(2) VALUE B"10".
          05 GB PIC 1(4) VALUE B"0110".
       01 H GROUP-USAGE BIT.
          05 HA PIC 1(6) VALUE B"000000".
       01 B6 PIC 1(6) USAGE BIT VALUE B"111111".
       01 B3 PIC 1(3) USAGE BIT VALUE B"111".
       01 B8 PIC 1(8) USAGE BIT.
       01 A3 PIC 1(3) USAGE BIT VALUE B"010".
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE H = G B-AND B6
           DISPLAY "H1=[" H "]"
           COMPUTE H = ZERO
           DISPLAY "HZ=[" H "]"
           COMPUTE H = G
           DISPLAY "H2=[" H "]"
           COMPUTE B6 H = G B-XOR G END-COMPUTE
           DISPLAY "M1=[" B6 "] M2=[" H "]"
           COMPUTE B3 = G B-OR B"000111"
           DISPLAY "B3=[" B3 "]"
           COMPUTE B8 = G B-OR B"000111"
           DISPLAY "B8=[" B8 "]"
           COMPUTE B8 = G B-OR A3
           DISPLAY "W8=[" B8 "]"
           COMPUTE H = ALL ZERO
           DISPLAY "AZ=[" H "]"
           COMPUTE H = B-NOT ZERO
           DISPLAY "NZ=[" H "]"
           COMPUTE H = ZERO B-AND G
           DISPLAY "ZB=[" H "]"
           GOBACK.
       END PROGRAM PB157CB.
      *>--- test
      *> id: pb157-compute-all-literal
      *> rules: [SR-14.9.8.3-3]
      *> portable: unverified
      *>---
      *> ISO 14.9.8.3 SR3: a boolean-compute expression shall not
      *> consist solely of the figurative constant ALL literal. The
      *> ACTUAL prohibition was never pinned - only the bare-ZERO
      *> misfire was (kb/Work PB51/PB157; a bare ZERO is now legal
      *> per 8.3.3.6.3 SR1a while the ALL-written form still rejects).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB157N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B PIC 1(4) USAGE BIT.
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE B = ALL B"1"
           STOP RUN.
