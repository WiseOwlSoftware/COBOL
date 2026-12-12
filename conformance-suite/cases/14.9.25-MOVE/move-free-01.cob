*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb421-move-literal-then-corr
*> rules: [FMT-14.9.25.2]
*> portable: unverified
*>---
*> kb/Work PB421 — THE OTHER TWO ARMS OF THE SAME OVER-ACCEPTANCE, so the repair cannot be half applied
*> (feedback_two_arm_dispatch). The deleted `moveReceivingPhrase` alternative spelled the keyword
*> `(CORRESPONDING | CORR)` and the statement's sending position admits a LITERAL as well as an identifier, so
*> the shape had four spellings and a fix that reached only the identifier/CORRESPONDING pair would leave this
*> one compiling. §2023:14.9.25.2's two general formats admit neither: Format 2's keyword is written immediately
*> after MOVE, and §2023:14.9.25.3 SR11 makes CORR and CORRESPONDING equivalent — equivalent in the position the
*> format prints them, not in a position it does not.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB421NEG2.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 G1.
   05 F1 PIC X(3) VALUE "XYZ".
01 G2.
   05 F1 PIC X(3).
PROCEDURE DIVISION.
MAIN-PARA.
    MOVE "Q" CORR G1 TO G2.
    DISPLAY "REACHED".
    STOP RUN.
*>--- test
*> id: pb421-move-sending-then-corresponding
*> rules: [FMT-14.9.25.2]
*> portable: unverified
*>---
*> kb/Work PB421 — A CORRESPONDING PHRASE AFTER A MOVE SENDING OPERAND. §2023:14.9.25.2 prints exactly two general
*> formats (PDF page 694): Format 1 `MOVE { identifier-1 | literal-1 } TO { identifier-2 } …` and Format 2
*> `MOVE { CORRESPONDING | CORR } identifier-3 TO identifier-4`. Both place the WHOLE sending specification
*> directly after the verb, so neither admits a sending operand FOLLOWED by CORRESPONDING. Neither format
*> changed shape across 1985/2002/2014/2023.
*> WHAT THIS WITNESS PINS: `moveReceivingPhrase` used to carry a second alternative
*> `(CORRESPONDING | CORR) dataReference TO dataReference`, which composed with `MOVE moveSendingOperand
*> moveReceivingPhrase` to admit this shape. The binder could not build it, fell through to a BoundUnsupported,
*> and the compiler EMITTED A PROGRAM: this source compiled with no diagnostic at all and died at run time with
*> `NotImplementedCobolFeatureException: … MOVE CORRESPONDING / unsupported MOVE form`, claiming an
*> unimplemented COBOL feature about source the standard has no format for. "REACHED" never printed.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB421NEG1.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC X(4) VALUE "ABCD".
01 G1.
   05 F1 PIC X(3) VALUE "XYZ".
01 G2.
   05 F1 PIC X(3).
PROCEDURE DIVISION.
MAIN-PARA.
    MOVE A CORRESPONDING G1 TO G2.
    DISPLAY "REACHED".
    STOP RUN.
*>--- test
*> id: pb6096-move-corr-two-receivers
*> rules: [FMT-14.9.25.2, 1985-FMT-VI.6.19.2]
*> portable: unverified
*>---
*> kb/Work PB6096. §2023:14.9.25.2 Format 2 and §1985:VI.6.19.2 print exactly ONE receiving identifier after TO (no ellipsis follows it),
*> so a second receiver is refused at every edition. WHAT THIS PINS: the refusal says MOVE CORRESPONDING names exactly
*> one receiving item (COBOL2269), not 'A period may be missing' (COBOL0307) about the previous sentence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6096MV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1.
           05 F1 PIC 9(3).
       01  G2.
           05 F1 PIC 9(3).
       01  G3.
           05 F1 PIC 9(3).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE CORR G1 TO G2 G3.
           STOP RUN.
*>--- test
*> id: pb6113-move-size-error-no-receiver
*> rules: [FMT-14.9.25.2, 1985-FMT-VI.6.19.2]
*> portable: unverified
*>---
*> kb/Work PB6113. A MOVE with no receiver written in the ON SIZE ERROR phrase of an ADD (a phrase that holds an imperative
*> statement) lacks identifier-2 of §2023:14.9.25.2 (§1985:VI.6.19.2 the same) and is refused at every
*> edition. WHAT THIS PINS: the refusal names the MOVE statement and the operand it still needs (COBOL5506, 'ends the MOVE
*> statement where an operand is still due'), as it does outside a phrase, not the bare COBOL0001 "unexpected '.'".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6113MS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           ADD 1 TO N ON SIZE ERROR MOVE 1 TO.
           STOP RUN.
*>--- test
*> id: pb6113-search-at-end-move-no-receiver
*> rules: [FMT-14.9.25.2, 1985-FMT-VI.6.19.2]
*> portable: unverified
*>---
*> kb/Work PB6113. §2023:14.9.25.2 Format 1 prints 'MOVE ... TO { identifier-2 } ...' with identifier-2 in unbracketed braces,
*> and §1985:VI.6.19.2 prints it the same way: the receiving operand after TO is required. This MOVE stands in the AT END
*> phrase of a SEARCH and ends at the separator period right after TO, so it lacks its receiver and is refused at every
*> edition. WHAT THIS PINS: the refusal names the MOVE statement and the operand it still needs (COBOL5506, 'ends the
*> MOVE statement where an operand is still due'), not the bare COBOL0001 "unexpected '.'".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6113SM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05 E PIC 9 OCCURS 3 INDEXED BY IX.
       PROCEDURE DIVISION.
       MAIN-P.
           SEARCH E AT END MOVE 1 TO.
           STOP RUN.
*>--- test
*> id: pb6114-move-corr-then-section-header
*> rules: [FMT-14.9.25.2, 1985-FMT-VI.6.19.2]
*> portable: unverified
*>---
*> kb/Work PB6114. MOVE CORRESPONDING Format 2 prints exactly one receiving identifier, but the word after the completed
*> statement here begins a SECTION header, so the statement is whole and the separator period before the header is missing.
*> WHAT THIS PINS: the refusal is COBOL0307 (a period may be missing), not COBOL2269 'is not a second receiver'. The case
*> fails if the header is read as a receiver again.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6114M.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1.
           05 F1 PIC 9(3).
       01  G2.
           05 F1 PIC 9(3).
       PROCEDURE DIVISION.
       MAIN-P SECTION.
           MOVE CORR G1 TO G2
       S2 SECTION.
           STOP RUN.
*>--- test
*> id: pb2746_carrier_store_both_lanes
*> rules: [GR-14.6.9.2-2, GR-14.9.25.4-9]
*> accept: [2014]
*> portable: unverified
*>---
      *> kb/Work PB2746. One variable-length group MOVE, received by a group of WORKING-STORAGE (a declared
      *> record) and by an EXTERNAL group (a shared storage cell): both lanes store each carried component
      *> through the same runtime operation, so they must agree.
      *> X = the EXCESS PART. 14.9.25.4 GR9: "each location that occupies the excess part is space filled",
      *> and 14.6.9.4: "the current capacity of the dynamic table is unaffected, and each element of the
      *> dynamic table is space-filled" - capacity 2 stays and both elements are spaces (never recreated at
      *> capacity zero, which is what an empty CARRIED table means).
      *> L = a CARRIED pair. 8.5.1.10.4: "If the maximum length is reached, the value is truncated on the
      *> right as necessary" - ABCDEFG into LIMIT 4 is ABCD; 14.6.9.2 recreates the table from the sender's
      *> one element ZZZ and fills it to its FROM 2 minimum with space-filled elements, so the capacity is 2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2746LANES.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 EA PIC ZZ9.
       01 SFIX.
          05 SF-A PIC X(2) VALUE "PQ".
       01 RTAB.
          05 RT-A PIC X(2).
          05 RT-T PIC X(3) OCCURS DYNAMIC CAPACITY IN RT-C FROM 2.
       01 XTAB EXTERNAL.
          05 XT-A PIC X(2).
          05 XT-T PIC X(3) OCCURS DYNAMIC CAPACITY IN XT-C FROM 2.
       01 SDYN.
          05 SD-A PIC X(2) VALUE "MN".
          05 SD-L PIC X DYNAMIC LENGTH LIMIT 8.
          05 SD-T PIC X(3) OCCURS DYNAMIC CAPACITY IN SD-C FROM 1.
       01 RVAR.
          05 RV-A PIC X(2).
          05 RV-L PIC X DYNAMIC LENGTH LIMIT 4.
          05 RV-T PIC X(3) OCCURS DYNAMIC CAPACITY IN RV-C FROM 2.
       01 XVAR EXTERNAL.
          05 XV-A PIC X(2).
          05 XV-L PIC X DYNAMIC LENGTH LIMIT 4.
          05 XV-T PIC X(3) OCCURS DYNAMIC CAPACITY IN XV-C FROM 2.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "111" TO RT-T (1).
           MOVE "222" TO RT-T (2).
           MOVE "111" TO XT-T (1).
           MOVE "222" TO XT-T (2).
           MOVE SFIX TO RTAB.
           MOVE RT-C TO EA.
           DISPLAY "DX=[" RT-A "]" EA "[" RT-T (1) "][" RT-T (2) "]".
           MOVE SFIX TO XTAB.
           MOVE XT-C TO EA.
           DISPLAY "CX=[" XT-A "]" EA "[" XT-T (1) "][" XT-T (2) "]".
           MOVE "ABCDEFG" TO SD-L.
           MOVE "ZZZ" TO SD-T (1).
           MOVE SDYN TO RVAR.
           MOVE RV-C TO EA.
           DISPLAY "DL=[" RV-A "][" RV-L "]" EA "[" RV-T (1) "]".
           MOVE SDYN TO XVAR.
           MOVE XV-C TO EA.
           DISPLAY "CL=[" XV-A "][" XV-L "]" EA "[" XV-T (1) "]".
           GOBACK.
END PROGRAM PB2746LANES.
*>--- test
*> id: pb370_move_function_value_digits
*> rules: [GR-14.9.25.4-1]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO §2023:14.9.25.4 GR1 writes a MOVE with several receiving
      *> operands out as an equivalence - "MOVE a (b) TO b, c (b)" is
      *> "equivalent to: MOVE a (b) TO temp / MOVE temp TO b / MOVE temp
      *> to c (b)", where 'temp' is "an intermediate result item provided
      *> by the implementor" - so each receiver of a multi-receiver MOVE
      *> holds what a single-receiver MOVE of the same sender stores in
      *> it. For a numeric function-identifier the intermediate is the
      *> §2023:15.4 temporary, and it must keep every digit a receiver takes
      *> (kb/Work PB370):
      *>   F  MOVE FUNCTION PI TO S1 S2 S3 E1: each receiver equals the
      *>      single-receiver MOVE into its twin - twelve fraction digits
      *>      into PIC 9V9(12), five into PIC 9V9(5), fourteen into the
      *>      numeric-edited PIC 9.9(14).
      *>   I  MOVE FUNCTION NUMVAL (25 digits) TO B1 B2: each receiver
      *>      holds the 25-digit value NUMVAL returns, "the numeric
      *>      value represented by argument-1" (§2023:15.67.4 RV1, as the
      *>      single receiver B3 does.
      *>   O  MOVE FUNCTION PI TO S (I) S (3) with EC-BOUND checking
      *>      enabled: two subscripted receivers store the same twelve
      *>      digits.
      *>   L  MOVE FUNCTION PI TO F (I) F (3), FLOAT-LONG receivers: each
      *>      stores the binary64 value the single-receiver MOVE into its
      *>      twin G stores, every significant digit of it.
      *>   M  MOVE FUNCTION EXP (100) TO F (I) F (3): a magnitude (about
      *>      2.69E+43) no 38-digit fixed-point intermediate holds.
      *>   N  MOVE FUNCTION NUMVAL ("1.23456789012345") TO F (I) F (3): an
      *>      exact-valued function, fourteen fraction digits.
      *>   Q  MOVE FUNCTION SQRT (2) TO H (I) H (3), FLOAT-SHORT receivers.
      *>   R  MOVE FUNCTION PI TO F1 F2: two FLOAT-LONG receivers.
      *>   X  MOVE FUNCTION PI TO F1 S1: a FLOAT-LONG receiver beside a
      *>      PIC 9V9(12) one - each equals its single-receiver twin.
      *>   Y  MOVE FUNCTION EXP (100) TO D (I) D (3), floating-point
      *>      numeric-edited receivers PIC +9.9(9)E+99 (no fixed scale):
      *>      the same edited image their twin DQ takes, +2.688117141E+43.
      *>   Z  MOVE FUNCTION NUMVAL ("1.2345678901234567890123") TO W (I)
      *>      W (3), PIC +9.9(20)E+99: an exact-valued function into a 21-digit
      *>      edited significand, truncated there (§2023:14.6.8.4 GR2 to
      *>      +1.23456789012345678901E+00 as its twin WQ is - more digits
      *>      than a binary64 intermediate carries.
      *>   K  The same value TO WQ WS, a 21-digit and a 6-digit edited
      *>      receiver: each equals its single-receiver twin.
      *>   V  MOVE FUNCTION PI TO W (I) W (3): a binary64 value into the
      *>      21-digit edited receivers equals its twin.
      *>   P  MOVE FUNCTION NUMVAL ("-1.2345678901234567890123") TO F1 WQ:
      *>      a FLOAT-LONG beside an edited receiver - each equals its twin.
      *>   J  The 22-digit NUMVAL value TO SL (I) SL (3) and TO SL1 SL2,
      *>      all PIC S9(3)V9(28): every one of the 28 fraction digits the
      *>      receivers take (the returned value's 21 integer digits would
      *>      leave seventeen within a 38-digit intermediate).
      *>   B  MOVE FUNCTION NUMVAL ("1234567890123456789012.123456789")
      *>      TO XB YB, PIC 9(31) and PIC V9(28): 59 digit positions
      *>      between them, more than a 38-digit fixed-point intermediate
      *>      holds, and each receiver equals its single-receiver twin -
      *>      all 22 integer digits in XB and all nine fraction digits in
      *>      YB. The negative value into PIC S9(31) and PIC SV9(28) too,
      *>      and an INTEGER function into PIC 9(31) beside PIC V9(28).
      *>   W  MOVE FUNCTION INTEGER (I) TO V1 V2, PIC V99: an integer
      *>      value into all-fraction receivers stores zero in each.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB370FD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S1 PIC 9V9(12).
       01 S2 PIC 9V9(12).
       01 S3 PIC 9V9(5).
       01 E1 PIC 9.9(14).
       01 P12 PIC 9V9(12).
       01 P5 PIC 9V9(5).
       01 PE PIC 9.9(14).
       01 B1 PIC 9(25).
       01 B2 PIC 9(25).
       01 B3 PIC 9(25).
       01 ST.
          05 S PIC 9V9(12) OCCURS 3 TIMES.
       01 FT.
          05 F USAGE FLOAT-LONG OCCURS 3 TIMES.
          05 H USAGE FLOAT-SHORT OCCURS 3 TIMES.
       01 G  USAGE FLOAT-LONG.
       01 GH USAGE FLOAT-SHORT.
       01 F1 USAGE FLOAT-LONG.
       01 F2 USAGE FLOAT-LONG.
       01 DT.
          05 D PIC +9.9(9)E+99 OCCURS 3 TIMES.
       01 DQ PIC +9.9(9)E+99.
       01 WT.
          05 W PIC +9.9(20)E+99 OCCURS 3 TIMES.
       01 WQ PIC +9.9(20)E+99.
       01 WQ2 PIC +9.9(20)E+99.
       01 WS PIC -9.9(5)E+99.
       01 WS2 PIC -9.9(5)E+99.
       01 SLT.
          05 SL PIC S9(3)V9(28) OCCURS 3 TIMES.
       01 SL1 PIC S9(3)V9(28).
       01 SL2 PIC S9(3)V9(28).
       01 SLQ PIC S9(3)V9(28).
       01 V1 PIC V99.
       01 XB PIC 9(31).
       01 YB PIC V9(28).
       01 XBQ PIC 9(31).
       01 YBQ PIC V9(28).
       01 XS PIC S9(31).
       01 YS PIC SV9(28).
       01 XSQ PIC S9(31).
       01 YSQ PIC SV9(28).
       01 V2 PIC V99.
       01 I  PIC 99 VALUE 2.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION PI TO P12
           MOVE FUNCTION PI TO P5
           MOVE FUNCTION PI TO PE
           MOVE FUNCTION PI TO S1 S2 S3 E1
           IF S1 = P12 AND S2 = P12 DISPLAY "F S1 S2 EQUAL"
                                ELSE DISPLAY "F S1 S2 DIFFER " S1 " " S2
           END-IF
           IF S3 = P5 DISPLAY "F S3 EQUAL"
                      ELSE DISPLAY "F S3 DIFFER " S3
           END-IF
           IF E1 = PE DISPLAY "F E1 EQUAL"
                      ELSE DISPLAY "F E1 DIFFER " E1
           END-IF
           MOVE FUNCTION NUMVAL ("1234567890123456789012345") TO B1 B2
           MOVE FUNCTION NUMVAL ("1234567890123456789012345") TO B3
           DISPLAY "I " B1 " " B2 " " B3
           >>TURN EC-BOUND CHECKING ON
           MOVE FUNCTION PI TO S (I) S (3)
           IF S (I) = P12 AND S (3) = P12 DISPLAY "O S (I) EQUAL"
                       ELSE DISPLAY "O S (I) DIFFER " S (I)
           END-IF
           MOVE FUNCTION PI TO F (I) F (3)
           MOVE FUNCTION PI TO G
           IF F (I) = G AND F (3) = G DISPLAY "L F (I) EQUAL " F (I)
                     ELSE DISPLAY "L F (I) DIFFER " F (I) " " G
           END-IF
           MOVE FUNCTION EXP (100) TO F (I) F (3)
           MOVE FUNCTION EXP (100) TO G
           IF F (I) = G AND F (3) = G DISPLAY "M F (I) EQUAL"
                     ELSE DISPLAY "M F (I) DIFFER " F (I) " " G
           END-IF
           MOVE FUNCTION NUMVAL ("1.23456789012345") TO F (I) F (3)
           MOVE FUNCTION NUMVAL ("1.23456789012345") TO G
           IF F (I) = G AND F (3) = G DISPLAY "N F (I) EQUAL"
                     ELSE DISPLAY "N F (I) DIFFER " F (I) " " G
           END-IF
           MOVE FUNCTION SQRT (2) TO H (I) H (3)
           MOVE FUNCTION SQRT (2) TO GH
           IF H (I) = GH AND H (3) = GH DISPLAY "Q H (I) EQUAL"
                      ELSE DISPLAY "Q H (I) DIFFER " H (I) " " GH
           END-IF
           MOVE FUNCTION PI TO F1 F2
           MOVE FUNCTION PI TO G
           IF F1 = G AND F2 = G DISPLAY "R F1 F2 EQUAL"
                             ELSE DISPLAY "R F1 F2 DIFFER " F1 " " F2
           END-IF
           MOVE FUNCTION PI TO F1 S1
           IF F1 = G AND S1 = P12 DISPLAY "X F1 S1 EQUAL"
                               ELSE DISPLAY "X F1 S1 DIFFER " F1 " " S1
           END-IF
           MOVE FUNCTION EXP (100) TO D (I) D (3)
           MOVE FUNCTION EXP (100) TO DQ
           IF D (I) = DQ AND D (3) = DQ DISPLAY "Y D (I) EQUAL " D (I)
                      ELSE DISPLAY "Y D (I) DIFFER " D (I) " " DQ
           END-IF
           MOVE FUNCTION NUMVAL ("1.2345678901234567890123")
             TO W (I) W (3)
           MOVE FUNCTION NUMVAL ("1.2345678901234567890123") TO WQ
           IF W (I) = WQ AND W (3) = WQ DISPLAY "Z W (I) EQUAL " W (I)
                      ELSE DISPLAY "Z W (I) DIFFER " W (I) " " WQ
           END-IF
           MOVE FUNCTION NUMVAL ("1.2345678901234567890123") TO WS
           MOVE FUNCTION NUMVAL ("1.2345678901234567890123") TO WQ2 WS2
           IF WQ2 = WQ AND WS2 = WS DISPLAY "K WQ2 WS2 EQUAL " WS2
                       ELSE DISPLAY "K WQ2 WS2 DIFFER " WQ2 " " WS2
           END-IF
           MOVE FUNCTION PI TO W (I) W (3)
           MOVE FUNCTION PI TO WQ
           IF W (I) = WQ AND W (3) = WQ DISPLAY "V W (I) EQUAL"
                      ELSE DISPLAY "V W (I) DIFFER " W (I) " " WQ
           END-IF
           MOVE FUNCTION NUMVAL ("-1.2345678901234567890123") TO G
           MOVE FUNCTION NUMVAL ("-1.2345678901234567890123") TO WQ
           MOVE FUNCTION NUMVAL ("-1.2345678901234567890123") TO F1 WQ2
           IF F1 = G AND WQ2 = WQ DISPLAY "P F1 WQ2 EQUAL " WQ2
                              ELSE DISPLAY "P F1 WQ2 DIFFER " F1 " " WQ2
           END-IF
           MOVE FUNCTION NUMVAL ("1.2345678901234567890123") TO SLQ
           MOVE FUNCTION NUMVAL ("1.2345678901234567890123")
             TO SL (I) SL (3)
           MOVE FUNCTION NUMVAL ("1.2345678901234567890123") TO SL1 SL2
           IF SL (I) = SLQ AND SL (3) = SLQ AND SL1 = SLQ AND SL2 = SLQ
                DISPLAY "J SL (I) SL1 SL2 EQUAL"
           ELSE DISPLAY "J SL (I) SL1 SL2 DIFFER " SL (I) " " SL1
           END-IF
           MOVE 0.5 TO V1 V2
           MOVE FUNCTION INTEGER (I) TO V1 V2
           IF V1 = 0 AND V2 = 0 DISPLAY "W V1 V2 ZERO"
                            ELSE DISPLAY "W V1 V2 DIFFER " V1 " " V2
           END-IF
           MOVE FUNCTION NUMVAL ("1234567890123456789012.123456789")
             TO XBQ
           MOVE FUNCTION NUMVAL ("1234567890123456789012.123456789")
             TO YBQ
           MOVE FUNCTION NUMVAL ("1234567890123456789012.123456789")
             TO XB YB
           IF XB = XBQ AND YB = YBQ DISPLAY "B XB YB EQUAL " XB " " YB
                        ELSE DISPLAY "B XB YB DIFFER " XB " " YB
           END-IF
           MOVE FUNCTION NUMVAL ("-1234567890123456789012.123456789")
             TO XSQ
           MOVE FUNCTION NUMVAL ("-1234567890123456789012.123456789")
             TO YSQ
           MOVE FUNCTION NUMVAL ("-1234567890123456789012.123456789")
             TO XS YS
           IF XS = XSQ AND YS = YSQ DISPLAY "B XS YS EQUAL " XS " " YS
                        ELSE DISPLAY "B XS YS DIFFER " XS " " YS
           END-IF
           MOVE FUNCTION INTEGER (1234567890123456789012345678901)
             TO XBQ
           MOVE 0.5 TO YB
           MOVE FUNCTION INTEGER (1234567890123456789012345678901)
             TO XB YB
           IF XB = XBQ AND YB = 0 DISPLAY "B XB YB INTEGER EQUAL " XB
                       ELSE DISPLAY "B XB YB INTEGER DIFFER " XB " " YB
           END-IF
           GOBACK.
END PROGRAM PB370FD.
*>--- test
*> id: pb886-bit-refmod-below-2002
*> rules: [GR-14.9.25.4-1]
*> portable: unverified
*>---
      *> The NEGATIVE below the introducing edition of conformance-suite/cases/14.9.25-MOVE/pb886_refmod_intermediate_positions.
      *> ISO 8.4.3.3.4 GR5 a)'s BIT-position arm ("If the usage of identifier-1 is bit, positions used in
      *> evaluation are bit positions") has an antecedent only a boolean data item can satisfy, and boolean data
      *> - the PICTURE symbol 1 and USAGE BIT (ISO §2023:8.5.2.5 Boolean category / §2023:13.18.60) - is a COBOL-2002
      *> introduction. Below 2002 the whole shape is refused at the DATA DIVISION entry, so no multi-receiver
      *> MOVE of a boolean slice can reach the intermediate at all.
      *> Witness for kb/Work PB886.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB886NEG85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BE             PIC 1(8) USAGE BIT VALUE B"10110011".
       01 B1             PIC 1(4) USAGE BIT.
       01 B2             PIC 1(4) USAGE BIT.
       PROCEDURE DIVISION.
           MOVE BE(1:4) TO B1 B2
           DISPLAY "B1=" B1 " B2=" B2
           STOP RUN.
*>--- test
*> id: pb886_refmod_dynamic_length_positions
*> rules: [GR-14.9.25.4-1]
*> accept: [2014]
*> portable: unverified
*>---
      *> kb/Work PB886 - the DYNAMIC LENGTH arm of the same rule (its own file because the construct is a
      *> COBOL-2014 introduction and cannot be written in the 2002 case). Every expected line is derived from
      *> the rule text, never from a run.
      *>
      *> ISO 14.9.25.4 GR1 - "MOVE a (b) TO b, c (b) / is equivalent to: / MOVE a (b) TO temp / MOVE temp TO b /
      *>   MOVE temp to c (b) / where 'temp' is an intermediate result item provided by the implementor." A
      *>   RESULT equivalence: the one-receiver and two-receiver forms owe the same value.
      *> ISO 8.5.1.10.4 - "A dynamic-length elementary item that is used as a sending operand or is
      *>   reference-modified is treated as a fixed-length data item whose length is the dynamic-length
      *>   elementary item's current length."
      *> ISO 8.4.3.3.4 GR5 b)/c) - leftmost-position and length are bounded by "the number of positions in the
      *>   data item referenced by identifier-1", which for this item is that current length; 13.18.19.4 GR2's
      *>   LIMIT phrase is its ceiling.
      *>
      *> EXPECTED OUTPUT, DERIVED FROM THE SPEC:
      *>
      *> DYN-ONE / DYN-TWO      DL holds "ABCDEFGH", so its current length is 8 and DL(2:5) is "BCDEF" - five
      *>                        character positions. Moved to a PIC X(6) receiver, 14.6.8's alignment pads one
      *>                        space on the right: "BCDEF ". Both forms owe it. An intermediate sized by the
      *>                        item's STATIC character occupancy - which is none, 8.5.1.10 - collapses to one
      *>                        position and gives "B     ".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB886DYN14.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 DL             PIC X DYNAMIC LENGTH LIMIT 20.
       01 D1             PIC X(6).
       01 D2             PIC X(6).
       PROCEDURE DIVISION.
           MOVE "ABCDEFGH" TO DL
           MOVE DL(2:5) TO D1
           DISPLAY "DYN-ONE=[" D1 "]"
           MOVE SPACES TO D1
           MOVE DL(2:5) TO D1 D2
           DISPLAY "DYN-TWO=[" D1 "][" D2 "]"
           GOBACK.
END PROGRAM PB886DYN14.
*>--- test
*> id: pb886_refmod_intermediate_positions
*> rules: [GR-14.9.25.4-1]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB886 - THE INTERMEDIATE THAT EXISTS TO PRESERVE THE SENDER MUST BE ABLE TO HOLD IT.
      *> Every expected line below is derived from the rule text, never from a run.
      *>
      *> ISO 14.9.25.4 GR1 - "If identifier-1 is reference-modified, subscripted, or is a function-identifier,
      *>   the reference modifier, subscript, or function-identifier is evaluated only once, immediately before
      *>   data is moved to the first of the receiving operands", and the rule writes the required shape out as
      *>   an equivalence: "MOVE a (b) TO b, c (b) / is equivalent to: / MOVE a (b) TO temp / MOVE temp TO b /
      *>   MOVE temp to c (b) / where 'temp' is an intermediate result item provided by the implementor."
      *>   BECAUSE IT IS A RESULT EQUIVALENCE, the one-receiver form and the two-receiver form owe the same
      *>   value in every receiver: 'temp' is a step of the lowering, never an observable difference.
      *> ISO 8.4.3.3.4 GR5 a) - "If the usage of identifier-1 is bit, positions used in evaluation are bit
      *>   positions; otherwise, positions used in evaluation are character positions", and GR5 b)/c) bound
      *>   leftmost-position and length by "the number of positions in the data item referenced by
      *>   identifier-1". The intermediate's capacity is therefore counted in THOSE positions.
      *> ISO 8.4.3.3.4 GR6 - "The unique data item has the same class, category, and usage as that defined for
      *>   identifier-1", with three lettered exceptions that name neither boolean nor national: a slice of a
      *>   boolean item is boolean and a slice of a national item is national.
      *>
      *> EXPECTED OUTPUT, DERIVED FROM THE SPEC:
      *>
      *> BIT-ONE / BIT-TWO      BE = B"10110011" is eight BOOLEAN positions (13.18.60.4 GR5). BE(1:4) is the
      *>                        leading four of them, "1011" (GR5 a): bit positions, because the usage is bit.
      *>                        The one-receiver and two-receiver forms owe the same answer, so
      *>                        BIT-ONE = 1011 and BIT-TWO = 1011/1011. An intermediate sized by the item's
      *>                        CHARACTER occupancy - one character, since 8.5.1.6.3 packs eight boolean
      *>                        positions into a byte - truncates the slice to "1" and pads: 1000/1000.
      *> NAT-ONE / NAT-TWO      NE = N"ABCDEF" is six NATIONAL positions; NE(1:4) is "ABCD" in four of them
      *>                        (GR5 a)'s "otherwise" arm, counted in the national alphabet by GR1's "national
      *>                        position"). Both forms owe ABCD.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB886POS02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BE             PIC 1(8) USAGE BIT VALUE B"10110011".
       01 B1             PIC 1(4) USAGE BIT.
       01 B2             PIC 1(4) USAGE BIT.
       01 NE             PIC N(6) USAGE NATIONAL VALUE N"ABCDEF".
       01 N1             PIC N(4) USAGE NATIONAL.
       01 N2             PIC N(4) USAGE NATIONAL.
       PROCEDURE DIVISION.
           MOVE BE(1:4) TO B1
           DISPLAY "BIT-ONE=" B1
           MOVE ALL B"0" TO B1
           MOVE BE(1:4) TO B1 B2
           DISPLAY "BIT-TWO=" B1 "/" B2

           MOVE NE(1:4) TO N1
           DISPLAY "NAT-ONE=" N1
           MOVE SPACES TO N1
           MOVE NE(1:4) TO N1 N2
           DISPLAY "NAT-TWO=" N1 "/" N2
           GOBACK.
END PROGRAM PB886POS02.
*>--- test
*> id: pb896-variable-length-group-to-elementary
*> rules: [GR-14.9.25.4-1]
*> portable: unverified
*>---
      *> kb/Work PB896 - THE COMPLEMENT OF tests/conformance/85/pb896_zero_length_group_sender.cob, and the
      *> reason that golden covers ISO 8.5.4 item 1 rather than items 5 and 7.
      *> 8.5.4's four GROUP shapes are all zero-length items, but only item 1 - "A group data item containing
      *> only an occurs-depending table in which the number of occurrences is zero" - can reach an ELEMENTARY
      *> receiving operand. Items 5 and 7 are VARIABLE-LENGTH groups, and ISO 14.9.25.3 SR9 requires the two
      *> operands of such a move to be compatible groups as specified in 8.5.1.12, so a variable-length group
      *> sender with an elementary receiver is refused at compile time and 14.9.25.4 GR1's run-time substitution
      *> is never reached. That is a rule, not a gap: this case is what makes it a MEASURED one.
      *> reject-at names 2014 and 2023 only because OCCURS DYNAMIC (ISO 13.18.38 Format 4) is a COBOL-2014
      *> introduction - below it the entry itself is refused by the edition gate, a different diagnostic.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB896NEGVLG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 VLG.
          05 VE           PIC X(1) OCCURS DYNAMIC CAPACITY IN VCAP.
       01 R-ALPH          PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
           MOVE VLG TO R-ALPH
           DISPLAY "R=[" R-ALPH "]"
           STOP RUN.
