      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2mul03_rounded_each_format
      *> rules: [2002-FMT-14.8.25.1]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.25.1 - both MULTIPLY formats, each written with the
      *> bare ROUNDED word on a receiver ("MULTIPLY BY identifier-2
      *> ROUNDED", "literal-2 GIVING identifier-3 ROUNDED") and with ON
      *> SIZE ERROR, NOT ON SIZE ERROR and END-MULTIPLY. Native
      *> arithmetic. §2002:14.6.3: without ROUNDED "truncation is
      *> relative to the size provided for the resultant identifier";
      *> with it the value "is increased by one in the low-order
      *> position whenever the most significant digit of the excess is
      *> greater than or equal to five".
      *>  M1 (by): MULTIPLY 1.5 BY A ROUNDED B, A=7 B=9 PIC 99:
      *>     §2002:14.8.25.3 GR1 stores each product in identifier-2:
      *>     10.5 rounds to 11, 13.5 truncates to 13; no size error so
      *>     NOT ON SIZE ERROR runs (§2002:14.6.4) -> M1 OK 11 13
      *>  M2 (by-giving): MULTIPLY 2.5 BY 3 GIVING Q ROUNDED QT: GR2
      *>     stores 7.5 in each identifier-3      -> M2 OK 08 07
      *>  M2R: MULTIPLY 1.9 BY 5 GIVING S ROUNDED, S PIC 9 = 9: 9.5
      *>     rounds to 10; §2002:14.6.4 judges the size error "after
      *>     radix point alignment and any rounding specified by the
      *>     ROUNDED phrase", and leaves S unchanged -> M2R SE 9
      *>  M1S: MULTIPLY 5 BY S: 45 exceeds PIC 9, S unchanged
      *>                                          -> M1S SE 9
      *> Why each leg can fail: ROUNDED applied to every receiver or to
      *> none (M1 11 14 / 10 13, M2 08 08 / 07 07), or the size test
      *> made before rounding (M2R NSE 9).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2MUL03.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A  PIC 99 VALUE 7.
       01 B  PIC 99 VALUE 9.
       01 Q  PIC 99 VALUE 0.
       01 QT PIC 99 VALUE 0.
       01 S  PIC 9  VALUE 9.
       PROCEDURE DIVISION.
       MAIN.
           MULTIPLY 1.5 BY A ROUNDED B
               ON SIZE ERROR DISPLAY "M1 SE"
               NOT ON SIZE ERROR DISPLAY "M1 OK " A " " B
           END-MULTIPLY.
           MULTIPLY 2.5 BY 3 GIVING Q ROUNDED QT
               ON SIZE ERROR DISPLAY "M2 SE"
               NOT ON SIZE ERROR DISPLAY "M2 OK " Q " " QT
           END-MULTIPLY.
           MULTIPLY 1.9 BY 5 GIVING S ROUNDED
               ON SIZE ERROR DISPLAY "M2R SE " S
               NOT ON SIZE ERROR DISPLAY "M2R NSE " S
           END-MULTIPLY.
           MULTIPLY 5 BY S
               ON SIZE ERROR DISPLAY "M1S SE " S
               NOT ON SIZE ERROR DISPLAY "M1S NSE " S
           END-MULTIPLY.
           GOBACK.
       END PROGRAM G2MUL03.
      *>--- test
      *> id: g2mul11_native_product_operands
      *> rules: [2002-GR-14.8.25.3-1, 2002-GR-14.8.25.3-2]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> No ARITHMETIC clause, so native arithmetic is in effect
      *>   (§2002:11.8.4.2 GR3). Every product is exact and fits its
      *>   receiver, so no rounding, truncation or size error enters.
      *> §2002:14.8.25.3 GR1 (format 1) - the multiplier is literal-1
      *>   or identifier-1, the multiplicand identifier-2, and the
      *>   product is stored as the new value of identifier-2:
      *>   F1 working storage: 6 BY A (7) -> 0042; M (2) BY B (5) ->
      *>      0010; -1.5 BY C (2.5) -> -3.75 (signed, two decimals).
      *>   F2 several identifier-2: 3 BY A (42) B (10) -> 0126 0030,
      *>      each its own product with the one multiplier.
      *>   F3 communication-section operands: CN (9(5) in the record
      *>      that redefines the input CD area, §2002:A.1.2.2 SR5) as
      *>      identifier-2 (7 x 6 = 42 -> 00042), and CM (2) BY the
      *>      CD's TEXT LENGTH TL (5, §2002:A.1.2.3 GR2) -> 0010.
      *> §2002:14.8.25.3 GR2 (format 2) - the product of literal-1 or
      *>   identifier-1 and literal-2 or identifier-2 is stored in each
      *>   identifier-3; identifier-1 and identifier-2 are unchanged:
      *>   G1 working storage: 12 BY 3 GIVING A -> 0036; A (36) BY M
      *>      (2) GIVING B (9(4)) and WE (numeric-edited -99.99) ->
      *>      B=0072 WE=[ 72.00]; A, M unchanged (0036, 2).
      *>   G2 communication-section operands: CN (7) BY TL (5) GIVING
      *>      CP 9(4) and CQ ZZZ9 (record items) -> 0035, "  35";
      *>      CN, TL unchanged (00007, 0005).
      *> Each leg fails if the product is stored in the wrong operand,
      *> a CD operand is refused or read from the wrong positions, or
      *> identifier-1/-2 of format 2 is altered.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2MUL11.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 M   PIC 9 VALUE 2.
       01 A   PIC 9(4) VALUE 7.
       01 B   PIC 9(4) VALUE 5.
       01 C   PIC S9V99 VALUE 2.5.
       01 CE  PIC -9.99.
       01 WE  PIC -99.99.
       COMMUNICATION SECTION.
       CD CDIN FOR INPUT
           SYMBOLIC QUEUE IS SQ
           TEXT LENGTH IS TL.
       01 INREC.
          05 FILLER PIC X(12).
          05 CN     PIC 9(5).
          05 CM     PIC 9.
          05 CP     PIC 9(4).
          05 CQ     PIC ZZZ9.
          05 FILLER PIC X(61).
       PROCEDURE DIVISION.
       MAIN.
           MULTIPLY 6 BY A.
           MULTIPLY M BY B.
           MULTIPLY -1.5 BY C.
           MOVE C TO CE.
           DISPLAY "F1 A=" A " B=" B " C=" CE.
           MULTIPLY 3 BY A B.
           DISPLAY "F2 A=" A " B=" B.
           MOVE 7 TO CN.
           MULTIPLY 6 BY CN.
           MOVE 2 TO CM.
           MOVE 5 TO TL.
           MULTIPLY CM BY TL.
           DISPLAY "F3 CN=" CN " TL=" TL.
           MULTIPLY 12 BY 3 GIVING A.
           DISPLAY "G1 A=" A.
           MULTIPLY A BY M GIVING B WE.
           DISPLAY "G1 B=" B " WE=[" WE "] A=" A " M=" M.
           MOVE 7 TO CN.
           MOVE 5 TO TL.
           MULTIPLY CN BY TL GIVING CP CQ.
           DISPLAY "G2 CP=" CP " CQ=[" CQ "] CN=" CN " TL=" TL.
           GOBACK.
       END PROGRAM G2MUL11.
      *>--- test
      *> id: g2mul01_cd_giving
      *> rules: [2002-SR-14.8.25.2-2]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.25.2 SR2 - "Identifier-3 shall reference a data
      *>   item of category numeric or numeric-edited." Each GIVING
      *>   receiver here is a communication-section item: the input
      *>   CD's TEXT LENGTH TL and MESSAGE COUNT MC (implicitly
      *>   integers of 4 and 6 digits, §2002:A.1.2.3 GR2 h, k), and
      *>   the numeric OC 9(4) and numeric-edited OD ZZZ9 of the
      *>   record under the output CD (§2002:A.1.2.2 SR9). The product
      *>   is stored in each identifier-3 (§2002:14.8.25.3 GR2):
      *>   1  6 x 7 = 42 into TL            -> 0042
      *>   2  12 x 3 = 36 into OD (ZZZ9)    -> "  36"
      *>   3  5 x 5 = 25 into OC and OD     -> 0025, "  25"
      *>   4  TL (42) x 2 = 84 into MC 9(6) -> 000084
      *>   Fails if a CD numeric or numeric-edited GIVING item is
      *>   refused, or edited/zero-filled wrongly. The alphanumeric CD
      *>   field refused as identifier-3 is g2mul02.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2MUL01.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD CDIN FOR INPUT
           SYMBOLIC QUEUE IS SQ
           TEXT LENGTH IS TL
           MESSAGE COUNT IS MC.
       CD CDOUT FOR OUTPUT
           TEXT LENGTH IS OTL.
       01 OUTREC.
          05 FILLER PIC X(10).
          05 OC     PIC 9(4).
          05 OD     PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN.
           MULTIPLY 6 BY 7 GIVING TL.
           DISPLAY "1 TL=" TL.
           MULTIPLY 12 BY 3 GIVING OD.
           DISPLAY "2 OD=[" OD "]".
           MULTIPLY 5 BY 5 GIVING OC OD.
           DISPLAY "3 OC=" OC " OD=[" OD "]".
           MULTIPLY TL BY 2 GIVING MC.
           DISPLAY "4 MC=" MC.
           GOBACK.
       END PROGRAM G2MUL01.
      *>--- test
      *> id: g2mul02_cd_giving_alphanumeric
      *> rules: [2002-SR-14.8.25.2-2]
      *> portable: unverified
      *>---
      *> §2002:14.8.25.2 SR2 - "Identifier-3 shall reference a data
      *>   item of category numeric or numeric-edited." SQ, an input
      *>   CD's SYMBOLIC QUEUE, is an elementary alphanumeric item of
      *>   12 characters (§2002:A.1.2.3 GR2a, so GIVING SQ is
      *>   refused at the MULTIPLY line. Fails if the CD field's
      *>   implicit category is not screened.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2MUL02.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD CDIN FOR INPUT
           SYMBOLIC QUEUE IS SQ.
       01 INREC PIC X(87).
       PROCEDURE DIVISION.
       MAIN.
           MULTIPLY 2 BY 3 GIVING SQ.
           STOP RUN.
      *>--- test
      *> id: pb5642-multiply-composite-counts-float-literal-2002
      *> rules: [2002-SR-14.8.25.2-4, 2002-GR-14.8.25.3-4]
      *> portable: unverified
      *>---
      *> kb/Work PB5642. §2002:14.8.25.2 SR4: the composite of operands
      *> of MULTIPLY is determined by using all of the operands, and
      *> §2002:14.6.6 SR2a leaves out only an intrinsic function and the
      *> binary and floating-point usages, so a floating-point literal is
      *> counted by the digits of its significand: W is 5 integer and 5
      *> fraction digits, the literal has 28 fraction digits, so the
      *> composite is 5 + 28 = 33 digits, over the 31 of SR2a:
      *> COBOL0805 at 2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5642-MUL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9(5)V9(5) VALUE 2.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MULTIPLY 1.0000000000000000000000000001E0 BY W.
           DISPLAY "W=" W.
           STOP RUN.
