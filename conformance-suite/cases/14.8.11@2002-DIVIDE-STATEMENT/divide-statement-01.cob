      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2div02_rounded_each_format
      *> rules: [2002-FMT-14.8.11.1]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.11.1 - the five DIVIDE formats, each written with
      *> the bare ROUNDED word on a receiver ("DIVIDE INTO identifier-2
      *> ROUNDED", "GIVING identifier-3 ROUNDED REMAINDER identifier-4")
      *> and with ON SIZE ERROR, NOT ON SIZE ERROR and END-DIVIDE.
      *> Native arithmetic (no ARITHMETIC clause). §2002:14.6.3: without
      *> ROUNDED "truncation is relative to the size provided for the
      *> resultant identifier"; with it "the absolute value of the
      *> resultant identifier is increased by one in the low-order
      *> position whenever the most significant digit of the excess is
      *> greater than or equal to five". §2002:14.8.11.3 GR2: "The
      *> dividend is identifier-2 or literal-2. The divisor is
      *> identifier-1 or literal-1."
      *>  F1 (into): DIVIDE 2 INTO A ROUNDED B, A=7 B=9 PIC 99: 3.5
      *>     rounds to 4, 4.5 truncates to 4; no size error, so NOT ON
      *>     SIZE ERROR runs (§2002:14.6.4)       -> F1 OK 04 04
      *>  F2 (into-giving): 10 / 4 = 2.5 GIVING Q ROUNDED QT
      *>                                          -> F2 OK 03 02
      *>  F3 (by-giving): 10 BY 4 GIVING QT Q ROUNDED (ROUNDED binds to
      *>     the receiver it follows)             -> F3 OK 02 03
      *>  F4 (into-remainder): 11 / 4 = 2.75, Q ROUNDED = 3; GR6c the
      *>     subsidiary quotient is "derived from the quotient by
      *>     truncation of digits at the least significant end" = 2, and
      *>     GR7 R = 11 - 2 * 4 = 3               -> F4 OK 03 03
      *>  F5 (by-remainder): 19 / 5 = 3.8, Q ROUNDED = 4, subsidiary 3,
      *>     R = 19 - 3 * 5 = 4                   -> F5 OK 04 04
      *>  F3R: 19 BY 2 GIVING S ROUNDED, S PIC 9 = 9: 9.5 rounds to 10;
      *>     §2002:14.6.4 size error case 3 is judged "after radix point
      *>     alignment and any rounding specified by the ROUNDED
      *>     phrase", and rule 2 leaves S unchanged -> F3R SE 9
      *>  F4R: 19 / 2 GIVING S ROUNDED REMAINDER R, R = 77: the quotient
      *>     store raises the size error, S stays 9, and GR6c develops
      *>     the remainder only "If the size error condition is not
      *>     raised", so R stays 77                -> F4R SE 9 77
      *>  F1Z: DIVIDE 0 INTO S: §2002:14.6.4 case 2 "if the divisor in
      *>     a divide operation or in a DIVIDE statement is zero"; rule 1
      *>     "the values of all of the resultant data items remain
      *>     unchanged"                           -> F1Z SE 9
      *> Why each leg can fail: ROUNDED applied to every receiver or to
      *> none (F1-F3 would print 04 05 / 03 04, 03 03, 03 03), the
      *> remainder taken from the rounded quotient (F4 R = 11 - 12),
      *> the size test made before rounding (F3R NSE 9), or the
      *> remainder stored after a quotient size error.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2DIV02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A  PIC 99 VALUE 7.
       01 B  PIC 99 VALUE 9.
       01 D4 PIC 9  VALUE 4.
       01 Q  PIC 99 VALUE 0.
       01 QT PIC 99 VALUE 0.
       01 R  PIC 99 VALUE 0.
       01 S  PIC 9  VALUE 9.
       PROCEDURE DIVISION.
       MAIN.
           DIVIDE 2 INTO A ROUNDED B
               ON SIZE ERROR DISPLAY "F1 SE"
               NOT ON SIZE ERROR DISPLAY "F1 OK " A " " B
           END-DIVIDE.
           DIVIDE D4 INTO 10 GIVING Q ROUNDED QT
               ON SIZE ERROR DISPLAY "F2 SE"
               NOT ON SIZE ERROR DISPLAY "F2 OK " Q " " QT
           END-DIVIDE.
           DIVIDE 10 BY D4 GIVING QT Q ROUNDED
               NOT ON SIZE ERROR DISPLAY "F3 OK " QT " " Q
           END-DIVIDE.
           DIVIDE D4 INTO 11 GIVING Q ROUNDED REMAINDER R
               ON SIZE ERROR DISPLAY "F4 SE"
               NOT ON SIZE ERROR DISPLAY "F4 OK " Q " " R
           END-DIVIDE.
           DIVIDE 19 BY 5 GIVING Q ROUNDED REMAINDER R
               ON SIZE ERROR DISPLAY "F5 SE"
               NOT ON SIZE ERROR DISPLAY "F5 OK " Q " " R
           END-DIVIDE.
           DIVIDE 19 BY 2 GIVING S ROUNDED
               ON SIZE ERROR DISPLAY "F3R SE " S
               NOT ON SIZE ERROR DISPLAY "F3R NSE " S
           END-DIVIDE.
           MOVE 77 TO R.
           DIVIDE 2 INTO 19 GIVING S ROUNDED REMAINDER R
               ON SIZE ERROR DISPLAY "F4R SE " S " " R
               NOT ON SIZE ERROR DISPLAY "F4R NSE " S " " R
           END-DIVIDE.
           DIVIDE 0 INTO S
               ON SIZE ERROR DISPLAY "F1Z SE " S
               NOT ON SIZE ERROR DISPLAY "F1Z NSE " S
           END-DIVIDE.
           GOBACK.
       END PROGRAM G2DIV02.
      *>--- test
      *> id: g2-divide-order-and-cd-operands
      *> rules: [2002-GR-14.8.11.3-4, 2002-GR-14.8.11.3-5, 2002-GR-14.8.11.3-6]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> Native arithmetic is in effect (no ARITHMETIC clause:
      *> §2002:11.8.4.2 GR3); no ROUNDED phrase, so stores truncate.
      *> §2002:14.8.11.3 GR4 (format 1) - "This divisor is used with each
      *> dividend, which is each identifier-2 proceeding from left to
      *> right. Item identification for identifier-2 is done as each
      *> dividend is determined."
      *>  F1: DIVIDE D(2) INTO I(6) T(I): I = 3 first, then T(I) is T(3):
      *>      90 / 2 = 45, and T(6) keeps 90   -> F1 I=3 T3=45 T6=90
      *>  F1 size error (§2002:14.6.6 4b, "only that data item remains
      *>      unchanged"): 20 / 0.5 = 40 into B, 5 / 0.5 = 10 overflows
      *>      A PIC 9                          -> SE, F1SE A=5 B=40
      *>  D4: CD dividends N1 N2 by the CD divisor DV: 100 / 8 = 12.5
      *>      and 30 / 8 = 3.75, truncated     -> D4=012 003
      *> §2002:14.8.11.3 GR5 (formats 2, 3) - "The quotient is then
      *> formed as specified in general rule 1 and stored in each
      *> identifier-3 as specified in 14.6.6".
      *>  F2 (format 3, BY): 100 / 8 = 12.5 into Q1 PIC 99 and Q2 PIC 9:
      *>      Q2 overflows and alone stays 0   -> SE, F2 12 0
      *>  F2I (format 2, INTO; GR2a: identifier-1 F is the divisor and
      *>      identifier-2 N the dividend): 100 / 8 = 12.5, Q1 = 12, Q2
      *>      overflows and alone stays 0      -> SE, F2I 12 0
      *>  D5: 100 / 8 into the CD item Q        -> D5=012
      *> §2002:14.8.11.3 GR6 (formats 4, 5) - the subsidiary quotient has
      *> identifier-3's digits; the remainder per GR7 is dividend minus
      *> subsidiary quotient times divisor; "Item identification of the
      *> data item referenced by identifier-4 is done after the
      *> quotient is stored in the data item referenced by identifier-3."
      *>  F4 (format 5, BY): 17 / 5 GIVING I REMAINDER T(I), I was 9:
      *>      I = 3, then T(3) gets 17 - 3 * 5 = 2, T(9) keeps 90
      *>                                       -> F4 I=3 T3=02 T9=90
      *>  F4I (format 4, INTO): DIVIDE Y INTO X, divisor 5, dividend 17,
      *>      the same stores                  -> F4I I=3 T3=02 T9=90
      *>  D6: CD quotient Q and remainder R: 100 / 8 -> Q = 12,
      *>      R = 100 - 12 * 8 = 4             -> D6=012 004
      *> Why each leg can fail: subscripts resolved at statement start
      *> (T(6), T(9) would change), a size error that leaves every
      *> receiver unchanged, or CD record items not stored as receivers.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2DIV01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D  PIC 9 VALUE 2.
       01 I  PIC 9 VALUE 6.
       01 TT.
          05 T PIC 99 OCCURS 9 VALUE 90.
       01 A  PIC 9 VALUE 5.
       01 B  PIC 99 VALUE 20.
       01 Q1 PIC 99 VALUE 0.
       01 Q2 PIC 9 VALUE 0.
       01 N  PIC 999 VALUE 100.
       01 F  PIC 9 VALUE 8.
       01 X  PIC 99 VALUE 17.
       01 Y  PIC 9 VALUE 5.
       COMMUNICATION SECTION.
       CD CDIN FOR INPUT
           SYMBOLIC QUEUE IS SQ.
       01 INREC.
          05 N1     PIC 9(3).
          05 N2     PIC 9(3).
          05 DV     PIC 9(3).
          05 Q      PIC 9(3).
          05 R      PIC 9(3).
          05 FILLER PIC X(72).
       PROCEDURE DIVISION.
       MAIN.
           DIVIDE D INTO I T(I).
           DISPLAY "F1 I=" I " T3=" T(3) " T6=" T(6).
           DIVIDE 0.5 INTO B A ON SIZE ERROR DISPLAY "SE" END-DIVIDE.
           DISPLAY "F1SE A=" A " B=" B.
           MOVE 100 TO N1. MOVE 30 TO N2. MOVE 8 TO DV.
           DIVIDE DV INTO N1 N2.
           DISPLAY "D4=" N1 " " N2.
           DIVIDE N BY F GIVING Q1 Q2 ON SIZE ERROR DISPLAY "SE"
           END-DIVIDE.
           DISPLAY "F2 " Q1 " " Q2.
           MOVE 0 TO Q1 Q2.
           DIVIDE F INTO N GIVING Q1 Q2 ON SIZE ERROR DISPLAY "SE"
           END-DIVIDE.
           DISPLAY "F2I " Q1 " " Q2.
           MOVE 100 TO N1. MOVE 0 TO Q.
           DIVIDE N1 BY DV GIVING Q.
           DISPLAY "D5=" Q.
           MOVE 9 TO I. MOVE 0 TO T(3).
           DIVIDE X BY Y GIVING I REMAINDER T(I).
           DISPLAY "F4 I=" I " T3=" T(3) " T9=" T(9).
           MOVE 9 TO I. MOVE 0 TO T(3).
           DIVIDE Y INTO X GIVING I REMAINDER T(I).
           DISPLAY "F4I I=" I " T3=" T(3) " T9=" T(9).
           MOVE 0 TO Q R.
           DIVIDE N1 BY DV GIVING Q REMAINDER R.
           DISPLAY "D6=" Q " " R.
           GOBACK.
       END PROGRAM G2DIV01.
      *>--- test
      *> id: g2div05_cd_status_key_dividend
      *> rules: [2002-SR-14.8.11.2-1]
      *> portable: unverified
      *>---
      *> §2002:14.8.11.2 SR1 - "Identifier-1 and identifier-2 shall
      *> reference an elementary data item of category numeric." SK, an
      *> output CD STATUS KEY, is "an elementary alphanumeric data item
      *> of 2 characters" (§2002:A.1.2.3 GR16c), so the format 1
      *> dividend SK is refused at the DIVIDE line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2DIV05.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Q  PIC 9(4) VALUE 0.
       01 W  PIC 9(4) VALUE 8.
       COMMUNICATION SECTION.
       CD CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       CD CDIN FOR INPUT.
       01 INREC.
          05 IQ     PIC X(12).
          05 FILLER PIC X(75).
       PROCEDURE DIVISION.
       MAIN.
           DIVIDE 2 INTO SK.
           STOP RUN.
       END PROGRAM G2DIV05.
      *>--- test
      *> id: g2div06_cd_symbolic_dest_divisor
      *> rules: [2002-SR-14.8.11.2-1]
      *> portable: unverified
      *>---
      *> §2002:14.8.11.2 SR1 - "Identifier-1 and identifier-2 shall
      *> reference an elementary data item of category numeric." SD1, an
      *> output CD SYMBOLIC DESTINATION, is "an elementary alphanumeric
      *> data item of 12 characters" (§2002:A.1.2.3 GR16d), so the
      *> divisor (identifier-1) SD1 is refused at the DIVIDE line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2DIV06.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Q  PIC 9(4) VALUE 0.
       01 W  PIC 9(4) VALUE 8.
       COMMUNICATION SECTION.
       CD CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       CD CDIN FOR INPUT.
       01 INREC.
          05 IQ     PIC X(12).
          05 FILLER PIC X(75).
       PROCEDURE DIVISION.
       MAIN.
           DIVIDE SD1 INTO W.
           STOP RUN.
       END PROGRAM G2DIV06.
      *>--- test
      *> id: g2div07_cd_record_group_dividend
      *> rules: [2002-SR-14.8.11.2-1]
      *> portable: unverified
      *>---
      *> §2002:14.8.11.2 SR1 - "Identifier-1 and identifier-2 shall
      *> reference an elementary data item of category numeric." INREC,
      *> the record under an input CD, is a group item, not elementary,
      *> so the format 1 dividend INREC is refused at the DIVIDE line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2DIV07.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Q  PIC 9(4) VALUE 0.
       01 W  PIC 9(4) VALUE 8.
       COMMUNICATION SECTION.
       CD CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       CD CDIN FOR INPUT.
       01 INREC.
          05 IQ     PIC X(12).
          05 FILLER PIC X(75).
       PROCEDURE DIVISION.
       MAIN.
           DIVIDE 2 INTO INREC.
           STOP RUN.
       END PROGRAM G2DIV07.
      *>--- test
      *> id: g2div04_cd_operand_categories
      *> rules: [2002-SR-14.8.11.2-1, 2002-SR-14.8.11.2-2]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.11.2 SR1 - "Identifier-1 and identifier-2 shall
      *> reference an elementary data item of category numeric."
      *> §2002:14.8.11.2 SR2 - "Identifier-3 and identifier-4 shall
      *> reference an elementary data item of category numeric or
      *> numeric-edited." Every DIVIDE here takes a permitted operand
      *> from an output CD: DESTINATION COUNT DC is "an integer"
      *> (§2002:A.1.2.3 GR16a) and TEXT LENGTH TL "an elementary data
      *> item whose implicit description is that of an integer of 4
      *> digits" (GR16b), so both are numeric. Native arithmetic,
      *> truncation (§2002:14.6.3); GR7 remainder = dividend minus
      *> subsidiary quotient times divisor.
      *>  D1 SR1 id-1 DC and id-2 TL: 17 / 2 = 8.5    -> D1 TL=0008
      *>  D2 SR1 id-1 DC: 17 / 2, Q = 8, R = 1        -> D2 Q=0008 R=0001
      *>  D3 SR1 id-2 TL BY id-1 DC, SR2 numeric-edited id-3 E PIC ZZZ9:
      *>     8 / 2 = 4                                -> D3 E=   4
      *>  D4 SR2 numeric-edited id-4 RE PIC ZZ9: 17 / 2, Q = 8,
      *>     R = 17 - 16 = 1                          -> D4 Q=0008 RE=  1
      *>  D5 SR2 CD id-3 TL and id-4 DC: 30 / 7, TL = 4, DC = 30 - 28
      *>                                              -> D5 TL=0004 DC=0002
      *> The refusals beside it (g2div05..g2div09) take an alphanumeric
      *> or group CD operand. Each line fails if a CD field's implicit
      *> numeric category is not seen (a refusal) or it is not stored
      *> as a receiver. COBOL0903 (the obsolete communication facility)
      *> is a warning.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2DIV04.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Q  PIC 9(4) VALUE 0.
       01 R  PIC 9(4) VALUE 0.
       01 E  PIC ZZZ9.
       01 RE PIC ZZ9.
       COMMUNICATION SECTION.
       CD CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       CD CDIN FOR INPUT.
       01 INREC.
          05 IQ     PIC X(12).
          05 FILLER PIC X(75).
       PROCEDURE DIVISION.
       MAIN.
           MOVE 17 TO TL. MOVE 2 TO DC.
           DIVIDE DC INTO TL.
           DISPLAY "D1 TL=" TL.
           DIVIDE DC INTO 17 GIVING Q REMAINDER R.
           DISPLAY "D2 Q=" Q " R=" R.
           DIVIDE TL BY DC GIVING E.
           DISPLAY "D3 E=" E.
           MOVE 0 TO Q.
           DIVIDE 17 BY DC GIVING Q REMAINDER RE.
           DISPLAY "D4 Q=" Q " RE=" RE.
           DIVIDE 7 INTO 30 GIVING TL REMAINDER DC.
           DISPLAY "D5 TL=" TL " DC=" DC.
           GOBACK.
       END PROGRAM G2DIV04.
      *>--- test
      *> id: g2div08_cd_giving_status_key
      *> rules: [2002-SR-14.8.11.2-2]
      *> portable: unverified
      *>---
      *> §2002:14.8.11.2 SR2 - "Identifier-3 and identifier-4 shall
      *> reference an elementary data item of category numeric or
      *> numeric-edited." SK, an output CD STATUS KEY, is alphanumeric
      *> (§2002:A.1.2.3 GR16c), so GIVING SK is refused at the DIVIDE
      *> line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2DIV08.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Q  PIC 9(4) VALUE 0.
       01 W  PIC 9(4) VALUE 8.
       COMMUNICATION SECTION.
       CD CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       CD CDIN FOR INPUT.
       01 INREC.
          05 IQ     PIC X(12).
          05 FILLER PIC X(75).
       PROCEDURE DIVISION.
       MAIN.
           DIVIDE 2 INTO W GIVING SK.
           STOP RUN.
       END PROGRAM G2DIV08.
      *>--- test
      *> id: g2div09_cd_remainder_symbolic_dest
      *> rules: [2002-SR-14.8.11.2-2]
      *> portable: unverified
      *>---
      *> §2002:14.8.11.2 SR2 - "Identifier-3 and identifier-4 shall
      *> reference an elementary data item of category numeric or
      *> numeric-edited." SD1, an output CD SYMBOLIC DESTINATION, is
      *> alphanumeric (§2002:A.1.2.3 GR16d), so REMAINDER SD1 is refused
      *> at the DIVIDE line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2DIV09.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Q  PIC 9(4) VALUE 0.
       01 W  PIC 9(4) VALUE 8.
       COMMUNICATION SECTION.
       CD CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       CD CDIN FOR INPUT.
       01 INREC.
          05 IQ     PIC X(12).
          05 FILLER PIC X(75).
       PROCEDURE DIVISION.
       MAIN.
           DIVIDE 2 INTO W GIVING Q REMAINDER SD1.
           STOP RUN.
       END PROGRAM G2DIV09.
