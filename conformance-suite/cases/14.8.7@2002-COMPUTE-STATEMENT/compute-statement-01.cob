      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2cmp04_format_phrases
      *> rules: [2002-FMT-14.8.7.1]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.7.1 -- Format 1 "COMPUTE { identifier-1
      *> [ ROUNDED ] } ... = arithmetic-expression-1", the choice-
      *> bracketed "ON SIZE ERROR imperative-statement-1" and NOT ON
      *> SIZE ERROR (zero, either or both, in either order) and the
      *> optional END-COMPUTE; Format 2 "COMPUTE { identifier-2 } ...
      *> = boolean-expression-1 [ END-COMPUTE ]". Every form is
      *> written and run; native arithmetic is in effect (no ARITHMETIC
      *> clause, §2002:11.8.4.2 GR3).
      *> Values: ROUNDED, §2002:14.6.3 ("increased by one in the
      *> low-order position whenever the most significant digit of the
      *> excess is greater than or equal to five"), else truncation;
      *> size error, §2002:14.6.4 (rule 1: "the values of all of the
      *> resultant data items remain unchanged from the values they
      *> had at the start of the execution"; rule 2: only the
      *> overflowing receiver is unchanged) and §2002:14.6.6 4b
      *> ("only that data item remains unchanged and processing
      *> proceeds to the next resulting data item to the right").
      *>  F1 X ROUNDED Y = 7 / 2 (3.5): X rounded 04, Y truncated 03,
      *>     ON then NOT ON, no size error   -> F1 NSE 04 03
      *>  F2 X ROUNDED Y ROUNDED = 9.5, no phrase -> F2 10 10
      *>  F3 Z (PIC 9, holds 7) = 50, NOT ON before ON: size error,
      *>     Z unchanged                     -> F3 SE 7
      *>  F4 Z = 5, NOT ON alone             -> F4 NSE 5
      *>  F5 Z = 12, ON alone, ended by the period -> F5 SE 5
      *>  F6 X ROUNDED Z ROUNDED = 9.6, ON alone: X = 10 stored,
      *>     Z (10 does not fit) alone unchanged -> F6 SE 10 5
      *>  F7 format 2, two receivers, END-COMPUTE: B-NOT 1100 = 0011,
      *>     B-OR 0001 = 0011 (§2002:8.8.2) -> F7 0011 0011
      *>  F8 format 2 ended by the period: 1100 B-XOR 1010 = 0110
      *>                                     -> F8 0110
      *> Fails if any of the forms is refused, a ROUNDED is applied to
      *> the wrong receiver, or a phrase runs on the wrong outcome.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CMP4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 99.
       01 Y PIC 99.
       01 Z PIC 9 VALUE 7.
       01 B1 PIC 1(4) VALUE B"1100".
       01 B2 PIC 1(4).
       01 B3 PIC 1(4).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE X ROUNDED Y = 7 / 2
               ON SIZE ERROR DISPLAY "F1 SE"
               NOT ON SIZE ERROR DISPLAY "F1 NSE " X " " Y
           END-COMPUTE
           COMPUTE X ROUNDED Y ROUNDED = 9.5 END-COMPUTE
           DISPLAY "F2 " X " " Y
           COMPUTE Z = 50
               NOT ON SIZE ERROR DISPLAY "F3 NSE " Z
               ON SIZE ERROR DISPLAY "F3 SE " Z
           END-COMPUTE
           COMPUTE Z = 5
               NOT ON SIZE ERROR DISPLAY "F4 NSE " Z
           END-COMPUTE
           COMPUTE Z = 12
               ON SIZE ERROR DISPLAY "F5 SE " Z.
           COMPUTE X ROUNDED Z ROUNDED = 9.6
               ON SIZE ERROR DISPLAY "F6 SE " X " " Z
           END-COMPUTE
           COMPUTE B2 B3 = B-NOT B1 B-OR B"0001" END-COMPUTE
           DISPLAY "F7 " B2 " " B3
           COMPUTE B2 = B1 B-XOR B"1010".
           DISPLAY "F8 " B2
           GOBACK.
       END PROGRAM G2CMP4.
      *>--- test
      *> id: g2cmp05_single_operand_and_evaluation
      *> rules: [2002-GR-14.8.7.3-1, 2002-GR-14.8.7.3-2]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> Native arithmetic is in effect (no ARITHMETIC clause:
      *> §2002:11.8.4.2 GR3). Non-integer results are shown through
      *> numeric-edited items, whose content the MOVE rules fix
      *> (§2002:14.5.8: "aligned by decimal point with zero fill or
      *> truncation at either end as required within the receiving
      *> character positions").
      *> §2002:14.8.7.3 GR1 -- "An arithmetic expression consisting of a
      *> single fixed-point numeric literal or a single fixed-point
      *> numeric data item evaluates to the exact value of that literal
      *> or identifier, before the application of any rounding,
      *> truncation, or decimal point alignment applicable for the
      *> COMPUTE statement". ROUNDED per §2002:14.6.3 (up by one when
      *> the most significant excess digit is >= 5), else truncation:
      *>  L1 X PIC 9V9 ROUNDED = 1.25 (exact 1.25)       -> L1 1.3
      *>  L2 X = 1.29, truncated                          -> L2 1.2
      *>  L3 X ROUNDED X2 = Y (PIC 9V99 1.25): X 1.3, X2 PIC 99V9
      *>     aligned and truncated 01.2                   -> L3 1.3 01.2
      *>  L4 a 31-digit item into PIC 9(18)V9(12) ROUNDED: the 13th
      *>     fraction digit 5 is the excess                -> L4 ...013
      *>  L5 a 31-digit literal into the same item, truncated -> ...210
      *>  A first approximation of the operand (a binary double, or any
      *>  intermediate of fewer than 31 digits) changes L4 or L5; a
      *>  rounding applied before the store changes L2.
      *> §2002:14.8.7.3 GR2 -- "Evaluation consists of determining the
      *> value of the arithmetic or boolean expression":
      *>  E1 (Y + 2) * 3 - 0.5 = 9.25 into Z PIC 99V9   -> E1 09.2
      *>  The boolean values, stored by §2002:14.8.7.3 GR3 ("moved to
      *>  the data item referenced by identifier-2 according to the
      *>  rules of the MOVE statement": §2002:14.5.8 "aligned at the
      *>  leftmost boolean position in the data item with zero fill or
      *>  truncation to the right"), operations by §2002:8.8.2:
      *>  E2 1100 B-AND 1010 = 1000 into PIC 1(8)        -> E2 10000000
      *>  E3 1100 B-OR 1010 = 1110 into PIC 1(2)         -> E3 11
      *>  E4 111111 B-XOR 1100 (extended to 110000) = 001111 into
      *>     PIC 1(8) and PIC 1(2)                 -> E4 00111100 00
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CMP5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X    PIC 9V9.
       01 X2   PIC 99V9.
       01 Y    PIC 9V99 VALUE 1.25.
       01 Z    PIC 99V9.
       01 W31  PIC 9(18)V9(13) VALUE
               123456789012345678.1234567890125.
       01 R30  PIC 9(18)V9(12).
       01 EX   PIC 9.9.
       01 EX2  PIC 99.9.
       01 ER30 PIC 9(18).9(12).
       01 B4   PIC 1(4) VALUE B"1100".
       01 B4B  PIC 1(4) VALUE B"1010".
       01 B6   PIC 1(6) VALUE B"111111".
       01 B8   PIC 1(8).
       01 B2   PIC 1(2).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE X ROUNDED = 1.25
           MOVE X TO EX
           DISPLAY "L1 " EX
           COMPUTE X = 1.29
           MOVE X TO EX
           DISPLAY "L2 " EX
           COMPUTE X ROUNDED X2 = Y
           MOVE X TO EX
           MOVE X2 TO EX2
           DISPLAY "L3 " EX " " EX2
           COMPUTE R30 ROUNDED = W31
           MOVE R30 TO ER30
           DISPLAY "L4 " ER30
           COMPUTE R30 = 987654321098765432.1098765432109
           MOVE R30 TO ER30
           DISPLAY "L5 " ER30
           COMPUTE Z = (Y + 2) * 3 - 0.5
           MOVE Z TO EX2
           DISPLAY "E1 " EX2
           COMPUTE B8 = B4 B-AND B4B
           DISPLAY "E2 " B8
           COMPUTE B2 = B4 B-OR B4B
           DISPLAY "E3 " B2
           COMPUTE B8 B2 = B6 B-XOR B4
           DISPLAY "E4 " B8 " " B2
           GOBACK.
       END PROGRAM G2CMP5.
      *>--- test
      *> id: g2cmp06_single_operand_standard
      *> rules: [2002-GR-14.8.7.3-1, 2002-GR-14.8.7.3-2]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> The arithmetic legs of g2cmp05 under ARITHMETIC IS STANDARD
      *> (§2002:11.8.4.2 GR2). §2002:14.8.7.3 GR1 -- "An arithmetic
      *> expression consisting of a single fixed-point numeric literal
      *> or a single fixed-point numeric data item evaluates to the
      *> exact value of that literal or identifier, before the
      *> application of any rounding, truncation, or decimal point
      *> alignment applicable for the COMPUTE statement and mode of
      *> arithmetic in effect": the rule names no mode, so the values
      *> are the native ones. The store is a MOVE and "The ROUNDED
      *> phrase applies only to this move" (§2002:14.6.6 GR3).
      *>  L1 X PIC 9V9 ROUNDED = 1.25                   -> L1 1.3
      *>  L2 X = 1.29, truncated                         -> L2 1.2
      *>  L3 X ROUNDED X2 = Y (1.25)                     -> L3 1.3 01.2
      *>  L4 31-digit item ROUNDED to 12 places          -> L4 ...013
      *>  L5 31-digit literal truncated to 12 places     -> L5 ...210
      *> §2002:14.8.7.3 GR2 -- "Evaluation consists of determining the
      *> value of the arithmetic or boolean expression":
      *>  E1 (Y + 2) * 3 - 0.5 = 9.25 (exact within the 32 digits of a
      *>     standard intermediate) into PIC 99V9         -> E1 09.2
      *> Fails if standard mode rounds the single operand, or the
      *> expression's intermediate, before the final move.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CMP6.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X    PIC 9V9.
       01 X2   PIC 99V9.
       01 Y    PIC 9V99 VALUE 1.25.
       01 Z    PIC 99V9.
       01 W31  PIC 9(18)V9(13) VALUE
               123456789012345678.1234567890125.
       01 R30  PIC 9(18)V9(12).
       01 EX   PIC 9.9.
       01 EX2  PIC 99.9.
       01 ER30 PIC 9(18).9(12).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE X ROUNDED = 1.25
           MOVE X TO EX
           DISPLAY "L1 " EX
           COMPUTE X = 1.29
           MOVE X TO EX
           DISPLAY "L2 " EX
           COMPUTE X ROUNDED X2 = Y
           MOVE X TO EX
           MOVE X2 TO EX2
           DISPLAY "L3 " EX " " EX2
           COMPUTE R30 ROUNDED = W31
           MOVE R30 TO ER30
           DISPLAY "L4 " ER30
           COMPUTE R30 = 987654321098765432.1098765432109
           MOVE R30 TO ER30
           DISPLAY "L5 " ER30
           COMPUTE Z = (Y + 2) * 3 - 0.5
           MOVE Z TO EX2
           DISPLAY "E1 " EX2
           GOBACK.
       END PROGRAM G2CMP6.
      *>--- test
      *> id: g2cmp01_numeric_receivers
      *> rules: [2002-SR-14.8.7.2-1]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.7.2 SR1 -- "Identifier-1 shall reference either an
      *> elementary numeric item or an elementary numeric-edited item."
      *> The accepted half: working-storage numeric and numeric-edited
      *> receivers, and the 2002 communication description entry's
      *> implicitly described numeric items (an obsolete facility at
      *> 2002, COBOL0903 warning): the input CD's TEXT LENGTH ("an
      *> integer of 4 digits, without an operational sign") and MESSAGE
      *> COUNT ("an integer of 6 digits"), §2002:A.1.2.3 GR2, and the
      *> output CD's DESTINATION COUNT and TEXT LENGTH, PICTURE 9(4),
      *> §2002:A.1.2.3 GR16. The refused half is g2cmp02 / g2cmp03.
      *> Values: 12.5 * 2 = 25 -> N1 PIC 9(3) "025", E1 PIC ZZ9.99
      *> " 25.00"; 10 / 3 ROUNDED into E2 PIC Z9.9 is 3.3 -> " 3.3"
      *> (numeric-edited receivers are displayed as their characters;
      *> a numeric item's conversion for DISPLAY is the implementor's,
      *> §2002:14.8.10.3 GR1, so only integers are displayed raw);
      *> 12 * 3 = 36 -> TL "0036", MC "000036"; DC "0002";
      *> TL + 1 = 37 -> OTL "0037".
      *> Fails if any of these receivers is refused, or a CD item is
      *> stored with a width other than its implicit description.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CMP1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N1 PIC 9(3).
       01 E1 PIC ZZ9.99.
       01 E2 PIC Z9.9.
       COMMUNICATION SECTION.
       CD CIN FOR INPUT
           SYMBOLIC QUEUE IS QN
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           MESSAGE COUNT IS MC.
       CD COUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS OTL.
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE N1 E1 = 12.5 * 2
           COMPUTE E2 ROUNDED = 10 / 3
           COMPUTE TL MC = 12 * 3
           COMPUTE DC = 2
           COMPUTE OTL = TL + 1
           DISPLAY "WS=" N1 " " E1 " " E2
           DISPLAY "CD=" TL " " MC " " DC " " OTL
           GOBACK.
       END PROGRAM G2CMP1.
      *>--- test
      *> id: g2cmp02_group_receiver
      *> rules: [2002-SR-14.8.7.2-1]
      *> portable: unverified
      *>---
      *> §2002:14.8.7.2 SR1 -- "Identifier-1 shall reference either an
      *> elementary numeric item or an elementary numeric-edited item."
      *> G1 is a group item, not elementary, though its only subordinate
      *> is numeric: the COMPUTE is refused at its line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CMP2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          02 N1 PIC 9.
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE G1 = 1 + 2
           STOP RUN.
      *>--- test
      *> id: g2cmp03_alphanumeric_receiver
      *> rules: [2002-SR-14.8.7.2-1]
      *> portable: unverified
      *>---
      *> §2002:14.8.7.2 SR1 -- "Identifier-1 shall reference either an
      *> elementary numeric item or an elementary numeric-edited item."
      *> A1 is an elementary alphanumeric item: the COMPUTE is refused
      *> at its line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CMP3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A1 PIC X(3).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE A1 = 1 + 2
           STOP RUN.
