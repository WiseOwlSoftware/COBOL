      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2-add-three-formats
      *> rules: [2002-FMT-14.8.2.1]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.2.1 - the three general formats of ADD, PDF page
      *> 437 rendered: format 1 ADD {id|lit}... TO {id [ROUNDED]}...;
      *> format 2 ADD {id|lit}... TO {id|lit} GIVING {id [ROUNDED]}...
      *> where TO is NOT underlined (optional); format 3 ADD
      *> {CORRESPONDING|CORR} id TO id [ROUNDED]; each with the ON SIZE
      *> ERROR / NOT ON SIZE ERROR pair in choice indicators (both, in
      *> either order) and an optional END-ADD.
      *> Values: §2002:14.8.2.3 GR1, GR2, GR3 and GR5; ROUNDED and
      *> truncation per §2002:14.6.3; size error per §2002:14.6.4.
      *> F1    A(1.5)+1 = 2.5 added to C=0 ROUNDED -> 03, D=0 -> 02.
      *> F1-SE S(9)+1 = 10 > PIC 9: size error, S unchanged -> 9;
      *>       NOT ON written before ON.
      *> F2    1.5+2+3 = 6.5 GIVING C ROUNDED -> 07, D -> 06
      *>       (literal-2 after TO).
      *> F2-TO A+B = 3.5 GIVING C -> 03 (TO written, no phrase).
      *> F2-NO A=1: ADD A B GIVING C, TO omitted, B is id-2 -> 03.
      *> F3    CORRESPONDING G1 TO G2 ROUNDED: F1 10+1=11, F2
      *>       10+1.5=11.5 rounded -> 12; G2 shows 1112.
      *> F3B   CORR G1 TO G2: F1 11+1=12, F2 12+1.5=13.5 truncated
      *>       -> 13; G2 shows 1213.
      *> Each leg fails if the form is refused, or a value is wrong.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2ADD03.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9V9 VALUE 1.5.
       01 B PIC 99 VALUE 2.
       01 C PIC 99 VALUE 0.
       01 D PIC 99 VALUE 0.
       01 S PIC 9 VALUE 9.
       01 G1.
          05 F1 PIC 99 VALUE 1.
          05 F2 PIC 9V9 VALUE 1.5.
       01 G2.
          05 F1 PIC 99 VALUE 10.
          05 F2 PIC 99 VALUE 10.
       PROCEDURE DIVISION.
       MAIN.
           ADD A 1 TO C ROUNDED D
               ON SIZE ERROR DISPLAY "F1 SE"
               NOT ON SIZE ERROR DISPLAY "F1 NSE " C " " D
           END-ADD
           ADD 1 TO S
               NOT ON SIZE ERROR DISPLAY "F1-SE NSE"
               ON SIZE ERROR DISPLAY "F1-SE SE " S
           END-ADD
           ADD A B TO 3 GIVING C ROUNDED D
               ON SIZE ERROR DISPLAY "F2 SE"
               NOT ON SIZE ERROR DISPLAY "F2 NSE " C " " D
           END-ADD
           ADD A TO B GIVING C
           DISPLAY "F2-TO " C
           MOVE 0 TO C
           MOVE 1 TO A
           ADD A B GIVING C
           DISPLAY "F2-NO " C
           MOVE 1.5 TO A
           ADD CORRESPONDING G1 TO G2 ROUNDED
               ON SIZE ERROR DISPLAY "F3 SE"
               NOT ON SIZE ERROR DISPLAY "F3 NSE " G2
           END-ADD
           ADD CORR G1 TO G2
           DISPLAY "F3B " G2
           GOBACK.
       END PROGRAM G2ADD03.
      *>--- test
      *> id: g2-add-native-no-digit-loss
      *> rules: [2002-GR-14.8.2.3-4]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.2.3 GR4 - "When native arithmetic is in effect and
      *> none of the operands is described with usage binary-char,
      *> binary-short, binary-long, binary-double, float-short,
      *> float-long, or float-extended, enough places shall be carried
      *> so as not to lose any significant digits during execution."
      *> No OPTIONS paragraph, so native arithmetic is in effect
      *> (§2002:11.8.4.2 GR3: "it is as if the ARITHMETIC clause were
      *> specified with the NATIVE phrase"); every
      *> operand is USAGE DISPLAY. Each sum needs more places than any
      *> one operand or than a 64-bit binary or a double carries:
      *> SUM3  3 x 999999999999999999 = 2999999999999999997 (19
      *>       digits) GIVING 9(20) -> 02999999999999999997.
      *> WIDE  999999999999999999 + 0.000000001 GIVING 9(18).9(9)
      *>       -> 999999999999999999.000000001 (edited receiver).
      *> MIXED 99999999.99 + .000000001 GIVING 9(8).9(9)
      *>       -> 99999999.990000001.
      *> CANCEL 999999999999999999 + (-999999999999999998) + 0.5
      *>       GIVING Z9.9 -> " 1.5" (a double loses the 0.5).
      *> CD    operands that are fields of an input CD: TEXT LENGTH
      *>       9(4) = 9999, MESSAGE COUNT 9(6) = 123456; ADD both TO
      *>       W (100) -> 133555; ADD 0.25 IN-LEN GIVING 9(4).99
      *>       -> 9999.25. The receivers of WIDE, MIXED and CD are
      *>       numeric-edited (§2002:14.8.2.2 SR4) so the decimal point
      *>       is in the data, not a DISPLAY convention.
      *> A leg fails if any low-order digit is lost.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2ADD04.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X1  PIC 9(18) VALUE 999999999999999999.
       01 X2  PIC 9(18) VALUE 999999999999999999.
       01 X3  PIC 9(18) VALUE 999999999999999999.
       01 RES PIC 9(20).
       01 TINY PIC V9(9) VALUE .000000001.
       01 WIDE PIC 9(18).9(9).
       01 F1  PIC 9(8)V99 VALUE 99999999.99.
       01 FR  PIC 9(8).9(9).
       01 SP  PIC S9(18) VALUE 999999999999999999.
       01 SN  PIC S9(18) VALUE -999999999999999998.
       01 HALF PIC V9 VALUE .5.
       01 ED  PIC Z9.9.
       01 W   PIC 9(6) VALUE 100.
       01 R   PIC 9(4).99.
       COMMUNICATION SECTION.
       CD  CDIN FOR INPUT
           SYMBOLIC QUEUE IS IN-QUEUE
           MESSAGE DATE IS IN-MDATE
           MESSAGE TIME IS IN-MTIME
           SYMBOLIC SOURCE IS IN-SOURCE
           TEXT LENGTH IS IN-LEN
           END KEY IS IN-END
           STATUS KEY IS IN-STATUS
           MESSAGE COUNT IS IN-COUNT.
       PROCEDURE DIVISION.
       MAIN.
           ADD X1 X2 X3 GIVING RES
           DISPLAY "SUM3 " RES
           ADD X1 TINY GIVING WIDE
           DISPLAY "WIDE " WIDE
           ADD F1 TINY GIVING FR
           DISPLAY "MIXED " FR
           ADD SP SN HALF GIVING ED
           DISPLAY "CANCEL [" ED "]"
           MOVE 9999 TO IN-LEN
           MOVE 123456 TO IN-COUNT
           ADD IN-LEN IN-COUNT TO W
           DISPLAY "CD-TO " W
           ADD 0.25 IN-LEN GIVING R
           DISPLAY "CD-GIVING " R
           GOBACK.
       END PROGRAM G2ADD04.
      *>--- test
      *> id: g2-add-corresponding-cd-group
      *> rules: [2002-GR-14.8.2.3-5]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.2.3 GR5 - "Data items within identifier-4 are
      *> selected to be added to selected data items within
      *> identifier-5 according to the rules specified in 14.6.5" and
      *> "The results are the same as if the user had referred to each
      *> pair of corresponding identifiers in separate ADD statements".
      *> At 2002 identifier-4 and identifier-5 may be groups in a record
      *> under a CD entry (§2002:A.1.1.2: the CD record area "may be
      *> implicitly redefined by user-specified record description
      *> entries"). CG is such a group; WG is in working-storage.
      *> §2002:14.6.5 GR3: "In an ADD or SUBTRACT statement, both of
      *> the data items are numeric data items" - FC is numeric in CG
      *> and alphanumeric in WG, so FC is no pair; FG and FE have no
      *> namesake, so they are no pair either.
      *>  A1: CG (10 20 30 40) TO WG (1 2 XYZ 5) -> 011 022 XYZ 005
      *>  A2: WG TO CG (identifier-5 in the CD record) -> 021 042 030 040
      *>  A3: FA of CG = 990; ADD CORR WG TO CG ON SIZE ERROR: the FA pair
      *>      990 + 11 = 1001 overflows PIC 9(3) and FA stays 990, the FB
      *>      pair 42 + 22 = 64 is stored, as two separate ADD statements
      *>      would; the SIZE ERROR imperative runs after all the implied
      *>      statements (§2002:14.6.5) -> SE then A3=990 064
      *> Why each leg can fail: a CD-record group that is not resolved
      *> as a group, a pair chosen by name alone (FC), a non-pair added
      *> (FG, FE), or a size error that stops at the first pair.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2ADD01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WG.
          05 FA PIC 9(3) VALUE 1.
          05 FB PIC 9(3) VALUE 2.
          05 FC PIC X(3) VALUE "XYZ".
          05 FE PIC 9(3) VALUE 5.
       COMMUNICATION SECTION.
       CD CDIN FOR INPUT
           SYMBOLIC QUEUE IS SQ.
       01 INREC.
          05 CG.
             10 FA PIC 9(3).
             10 FB PIC 9(3).
             10 FC PIC 9(3).
             10 FG PIC 9(3).
          05 FILLER PIC X(75).
       PROCEDURE DIVISION.
       MAIN.
           MOVE 10 TO FA OF CG.
           MOVE 20 TO FB OF CG.
           MOVE 30 TO FC OF CG.
           MOVE 40 TO FG.
           ADD CORRESPONDING CG TO WG.
           DISPLAY "A1=" FA OF WG " " FB OF WG " " FC OF WG " " FE.
           ADD CORRESPONDING WG TO CG.
           DISPLAY "A2=" FA OF CG " " FB OF CG " " FC OF CG " " FG.
           MOVE 990 TO FA OF CG.
           ADD CORR WG TO CG
               ON SIZE ERROR DISPLAY "SE"
           END-ADD.
           DISPLAY "A3=" FA OF CG " " FB OF CG.
           GOBACK.
       END PROGRAM G2ADD01.
      *>--- test
      *> id: g2-add-sr2-cd-alnum-addend
      *> rules: [2002-SR-14.8.2.2-2]
      *> portable: unverified
      *>---
      *> §2002:14.8.2.2 SR2 - "Identifier-1 and identifier-2 shall
      *> reference a numeric data item."  CX, identifier-1 of ADD CX
      *> TO CN, is an alphanumeric item (PIC X(4)) of a record under a
      *> CD entry (§2002:A.1.1.2).
      *> A prohibiting syntax rule: the program shall be refused.
      *> Fails if an alphanumeric CD addend is accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2ADS2A.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT.
       01  CREC.
           05 CX PIC X(4).
           05 CN PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           ADD CX TO CN
           DISPLAY "NOT REFUSED"
           STOP RUN.
       END PROGRAM G2ADS2A.
      *>--- test
      *> id: g2-add-sr2-cd-alnum-receiver
      *> rules: [2002-SR-14.8.2.2-2]
      *> portable: unverified
      *>---
      *> §2002:14.8.2.2 SR2 - "Identifier-1 and identifier-2 shall
      *> reference a numeric data item."  CX, identifier-2 of ADD 1 TO
      *> CX, is an alphanumeric item (PIC X(4)) of a record under a CD
      *> entry (§2002:A.1.1.2).
      *> A prohibiting syntax rule: the program shall be refused.
      *> Fails if an alphanumeric CD receiver is accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2ADS2B.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT.
       01  CREC.
           05 CX PIC X(4).
           05 CN PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           ADD 1 TO CX
           DISPLAY "NOT REFUSED"
           STOP RUN.
       END PROGRAM G2ADS2B.
      *>--- test
      *> id: g2-add-sr2-cd-numeric
      *> rules: [2002-SR-14.8.2.2-2]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.2.2 SR2 - "Identifier-1 and identifier-2 shall
      *> reference a numeric data item."  The accepted leg: both are
      *> numeric items of a record under a CD entry (§2002:A.1.1.2).
      *> Format 1 ADD CA CB TO CN: §2002:14.8.2.3 GR1, the addends
      *> (CA 10, CB 5) are summed and the sum added to CN (3): 18.
      *> Format 2 ADD CA CN GIVING CG: §2002:14.8.2.3 GR2, 10 + 18 = 28.
      *>   F1 0018
      *>   F2 0028
      *> Fails if numeric CD items are refused as ADD operands or the
      *> sums are wrong.  The refusal legs are
      *> g2-add-sr2-cd-alnum-addend
      *> and g2-add-sr2-cd-alnum-receiver.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2ADS2K.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT.
       01  CREC.
           05 CA PIC 9(4).
           05 CB PIC 9(4).
           05 CN PIC 9(4).
           05 CG PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 10 TO CA
           MOVE 5 TO CB
           MOVE 3 TO CN
           ADD CA CB TO CN
           DISPLAY "F1 " CN
           ADD CA CN GIVING CG
           DISPLAY "F2 " CG
           GOBACK.
       END PROGRAM G2ADS2K.
      *>--- test
      *> id: g2add02_corr_spelling_equivalent
      *> rules: [2002-SR-14.8.2.2-5]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.2.2 SR5 - "The words CORR and CORRESPONDING are
      *> equivalent." Format 3 of the 2002 ADD statement (14.8.2.1)
      *> spells the phrase either way, with the plain 2002 ROUNDED
      *> phrase and the SIZE ERROR phrases. Each leg runs the SAME
      *> statement under both spellings on identical targets, so the
      *> two must agree; the values come from the 2002 rules:
      *>  §2002:14.6.5 GR3: in ADD "both of the data items are
      *>    numeric data items" - pairs A, B, E; C (alphanumeric) and D
      *>    (no namesake) are not added.
      *>  L1 plain: A 2.0 + 1.25 = 3.25 truncated to 9(3)V9 -> 003.2
      *>    (§2002:14.6.3: truncation without ROUNDED); B 1 + 20 = 21;
      *>    E 200 + 50 = 250 -> 021 0032 QQQ 005 250.
      *>  L2 ROUNDED: §2002:14.6.3 "the absolute value of the resultant
      *>    identifier is increased by one in the low-order position
      *>    whenever the most significant digit of the excess is
      *>    greater than or equal to five": 3.25 -> 003.3.
      *>  L3 ON SIZE ERROR: E 200 + 900 = 1100 exceeds 9(3), so E keeps
      *>    200 while A and B are stored (§2002:14.6.4 size error rule
      *>    2) and the imperative runs once after all pairs
      *>    (§2002:14.6.5) -> SE then 021 0032 QQQ 005 200.
      *>  L4 NOT ON SIZE ERROR: the L1 targets plus S1 again: A 3.2 +
      *>    1.25 = 4.45 -> 004.4, B 41, E 300; no size error, so the
      *>    NOT SIZE ERROR imperative runs -> NSE then 041 0044 QQQ 005
      *>    300.
      *> Why each leg can fail: a spelling not accepted in one of the
      *> forms (with ROUNDED, SIZE ERROR, NOT SIZE ERROR, END-ADD), a
      *> spelling bound to a different statement, or the two spellings
      *> producing different pairs or results.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2ADD02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S1.
           05  A        PIC 9(3)V99 VALUE 1.25.
           05  B        PIC 9(3)    VALUE 20.
           05  C        PIC X(3)    VALUE "XYZ".
           05  E        PIC 9(3)    VALUE 50.
       01  S2.
           05  A        PIC 9(3)V99 VALUE 1.25.
           05  B        PIC 9(3)    VALUE 20.
           05  E        PIC 9(3)    VALUE 900.
       01  T1.
           05  B        PIC 9(3)    VALUE 1.
           05  A        PIC 9(3)V9  VALUE 2.0.
           05  C        PIC X(3)    VALUE "QQQ".
           05  D        PIC 9(3)    VALUE 5.
           05  E        PIC 9(3)    VALUE 200.
       01  T2.
           05  B        PIC 9(3)    VALUE 1.
           05  A        PIC 9(3)V9  VALUE 2.0.
           05  C        PIC X(3)    VALUE "QQQ".
           05  D        PIC 9(3)    VALUE 5.
           05  E        PIC 9(3)    VALUE 200.
       01  T3.
           05  B        PIC 9(3)    VALUE 1.
           05  A        PIC 9(3)V9  VALUE 2.0.
           05  C        PIC X(3)    VALUE "QQQ".
           05  D        PIC 9(3)    VALUE 5.
           05  E        PIC 9(3)    VALUE 200.
       01  T4.
           05  B        PIC 9(3)    VALUE 1.
           05  A        PIC 9(3)V9  VALUE 2.0.
           05  C        PIC X(3)    VALUE "QQQ".
           05  D        PIC 9(3)    VALUE 5.
           05  E        PIC 9(3)    VALUE 200.
       01  T5.
           05  B        PIC 9(3)    VALUE 1.
           05  A        PIC 9(3)V9  VALUE 2.0.
           05  C        PIC X(3)    VALUE "QQQ".
           05  D        PIC 9(3)    VALUE 5.
           05  E        PIC 9(3)    VALUE 200.
       01  T6.
           05  B        PIC 9(3)    VALUE 1.
           05  A        PIC 9(3)V9  VALUE 2.0.
           05  C        PIC X(3)    VALUE "QQQ".
           05  D        PIC 9(3)    VALUE 5.
           05  E        PIC 9(3)    VALUE 200.
       PROCEDURE DIVISION.
       P0.
           ADD CORR S1 TO T1.
           ADD CORRESPONDING S1 TO T2.
           DISPLAY "L1 CORR          " T1.
           DISPLAY "L1 CORRESPONDING " T2.
           ADD CORR S1 TO T3 ROUNDED.
           ADD CORRESPONDING S1 TO T4 ROUNDED.
           DISPLAY "L2 CORR          " T3.
           DISPLAY "L2 CORRESPONDING " T4.
           ADD CORR S2 TO T5
               ON SIZE ERROR DISPLAY "L3 CORR SE"
               NOT ON SIZE ERROR DISPLAY "L3 CORR NSE"
           END-ADD.
           ADD CORRESPONDING S2 TO T6
               ON SIZE ERROR DISPLAY "L3 CORRESPONDING SE"
               NOT ON SIZE ERROR DISPLAY "L3 CORRESPONDING NSE"
           END-ADD.
           DISPLAY "L3 CORR          " T5.
           DISPLAY "L3 CORRESPONDING " T6.
           ADD CORR S1 TO T1
               ON SIZE ERROR DISPLAY "L4 CORR SE"
               NOT ON SIZE ERROR DISPLAY "L4 CORR NSE"
           END-ADD.
           ADD CORRESPONDING S1 TO T2
               ON SIZE ERROR DISPLAY "L4 CORRESPONDING SE"
               NOT ON SIZE ERROR DISPLAY "L4 CORRESPONDING NSE"
           END-ADD.
           DISPLAY "L4 CORR          " T1.
           DISPLAY "L4 CORRESPONDING " T2.
           GOBACK.
       END PROGRAM G2ADD02.
      *>--- test
      *> id: g2-add-sr6-cd-elementary
      *> rules: [2002-SR-14.8.2.2-6]
      *> portable: unverified
      *>---
      *> §2002:14.8.2.2 SR6 - "Identifier-4 and identifier-5 shall be
      *> alphanumeric group items, national group items, or
      *> strongly-typed group items and shall not be described with
      *> level-number 66."  CN, identifier-5 of ADD CORRESPONDING, is an
      *> elementary item of a record under a CD entry (§2002:A.1.1.2).
      *> A prohibiting syntax rule: the program shall be refused.
      *> Fails if an elementary CD operand is accepted.  The accepted
      *> CD-group leg is g2-add-corresponding-cd-group.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2ADS6E.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WG.
           05 A PIC 9(3) VALUE 5.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT.
       01  CREC.
           05 CN PIC 9(4).
           05 CG.
              10 A PIC 9(3).
       PROCEDURE DIVISION.
       MAIN-P.
           ADD CORRESPONDING WG TO CN
           DISPLAY "NOT REFUSED"
           STOP RUN.
       END PROGRAM G2ADS6E.
      *>--- test
      *> id: g2-add-sr6-cd-level66
      *> rules: [2002-SR-14.8.2.2-6]
      *> portable: unverified
      *>---
      *> §2002:14.8.2.2 SR6 - identifier-4 and identifier-5 "shall not
      *> be described with level-number 66."  CRN is a level-66 RENAMES
      *> of CG THRU CQ in a record under a CD entry (§2002:A.1.1.2), the
      *> identifier-5 of ADD CORRESPONDING.
      *> A prohibiting syntax rule: the program shall be refused.
      *> Fails if a level-66 CD operand is accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2ADS6R.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WG.
           05 A PIC 9(3) VALUE 5.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT.
       01  CREC.
           05 CG.
              10 A PIC 9(3).
           05 CQ PIC 9(4).
       66  CRN RENAMES CG THRU CQ.
       PROCEDURE DIVISION.
       MAIN-P.
           ADD CORRESPONDING WG TO CRN
           DISPLAY "NOT REFUSED"
           STOP RUN.
       END PROGRAM G2ADS6R.
      *>--- test
      *> id: g2-add-sr6-elementary-id4
      *> rules: [2002-SR-14.8.2.2-6]
      *> portable: unverified
      *>---
      *> §2002:14.8.2.2 SR6 - "Identifier-4 and identifier-5 shall be
      *> alphanumeric group items, national group items, or strongly-
      *> typed group items and shall not be described with level-number
      *> 66."
      *> WE, identifier-4 of ADD CORRESPONDING, is elementary;
      *> identifier-5 CG is a group of a record under a CD entry
      *> (§2002:A.1.1.2), so only identifier-4 violates the rule.
      *> A prohibiting syntax rule: the program shall be refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2ADS6I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WE PIC 9(3) VALUE 5.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT.
       01  CREC.
           05 CG.
              10 A PIC 9(3).
       PROCEDURE DIVISION.
       MAIN-P.
           ADD CORRESPONDING WE TO CG
           DISPLAY "NOT REFUSED"
           STOP RUN.
       END PROGRAM G2ADS6I.
      *>--- test
      *> id: pb6488-s2-add-corr-2002
      *> rules: [2002-SR-14.8.2.2-6]
      *> portable: unverified
      *>---
      *> PB6488 S2: the 2002 counterpart of g2-add-sr6-cd-elementary, the same program. At --std 2002 the message cites this
      *> edition's own clause (checked with cite.py --check in §2002), never the §2023 one.
      *> §2002:14.8.2.2 SR6 - "Identifier-4 and identifier-5 shall be
      *> alphanumeric group items, national group items, or
      *> strongly-typed group items and shall not be described with
      *> level-number 66."  CN, identifier-5 of ADD CORRESPONDING, is an
      *> elementary item of a record under a CD entry (§2002:A.1.1.2).
      *> A prohibiting syntax rule: the program shall be refused.
      *> Fails if an elementary CD operand is accepted.  The accepted
      *> CD-group leg is g2-add-corresponding-cd-group.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6488S2ADDCORR2002.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WG.
           05 A PIC 9(3) VALUE 5.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT.
       01  CREC.
           05 CN PIC 9(4).
           05 CG.
              10 A PIC 9(3).
       PROCEDURE DIVISION.
       MAIN-P.
           ADD CORRESPONDING WG TO CN
           DISPLAY "NOT REFUSED"
           STOP RUN.
       END PROGRAM P6488S2ADDCORR2002.
