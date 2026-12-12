      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb4702_remainder_dividend_past_the_wide_form
      *> rules: [GR-14.9.12.4-6, GR-14.9.12.4-7, DOC-A.1-123, DOC-A.1-179]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB4702 (docs/CONFORMANCE.md DOC-A.1-123, DOC-A.1-70):
      *> the remainder of a DIVIDE ... GIVING ... REMAINDER is formed
      *> from the EXACT operands even when the dividend, aligned to
      *> identifier-3's places, is past the 256-bit wide form.
      *> ISO 14.9.12.4 7): "When native arithmetic is in effect, the
      *> remainder is the result of multiplying the subsidiary quotient
      *> and the divisor and subtracting the product from the dividend"
      *> and 6): the subsidiary quotient is "derived from the quotient
      *> by truncation of digits at the least significant end" (cite.py:
      *> OK for both). Native arithmetic is implementor-defined (8.8.1.3,
      *> OK), so CLAUDE.md rule 1 sends the choice to GnuCOBOL, whose
      *> cob_div_quotient / cob_div_remainder are exact.
      *>
      *> EXPECTED VALUES, DERIVED (Python integers): A = 10^18 - 1,
      *> K = 999, so A * A * A * K + 7 = 999 * A**3 + 7 and the divisor
      *> is A**3 (54 digits): the quotient is 999 and, truncated at 28
      *> places, 999.0000000000000000000000000000 (7 / A**3 is below
      *> 10^-28); the remainder is 999 * A**3 + 7 - 999 * A**3 = 7. The
      *> dividend aligned to 28 places has 85 digits, past the form,
      *> where its 34-digit image gave the remainder 0.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4702REMWIDE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A    PIC 9(18) VALUE 999999999999999999.
       01 K    PIC 999 VALUE 999.
       01 Q    PIC 9(3)V9(28).
       01 R2   PIC 9(3)V9(28).
       PROCEDURE DIVISION.
           DIVIDE FUNCTION ABS (A * A * A * K + 7)
               BY FUNCTION ABS (A * A * A)
               GIVING Q REMAINDER R2
           DISPLAY "Q  " Q
           DISPLAY "R2 " R2
           GOBACK.
       END PROGRAM PB4702REMWIDE.
      *>--- test
      *> id: pb3975_remainder_after_quotient_size_error_standard_decimal
      *> rules: [GR-14.9.12.4-6, GR-14.9.12.4-7, DOC-A.1-70]
      *> accept: [2014, 2023]
      *> portable: unverified
      *>---
      *> PB3975 - the standard-decimal twin of
      *> pb3975_remainder_after_quotient_size_error: DIVIDE ... GIVING
      *> identifier-3 REMAINDER identifier-4 when the QUOTIENT meets a
      *> size error, under ARITHMETIC IS STANDARD-DECIMAL. ISO 14.9.12.4
      *> rules 1 and 7 make the quotient and the remainder the
      *> expressions (dividend / divisor) and (dividend -
      *> (subsidiary-quotient * divisor)); the mode changes how they are
      *> evaluated, never which receivers a size error affects. With
      *> checking not enabled and no SIZE ERROR phrase, 14.6.13.1.3
      *> item 8 leaves the receivers to the implementor, and
      *> CONFORMANCE.md DOC-A.1-70 follows GnuCOBOL 3.2: the remainder
      *> is stored, from the quotient truncated at identifier-3's
      *> decimal point location with every integer digit kept. A NOT
      *> ON SIZE ERROR phrase alone keeps every receiver, as the ON
      *> phrase does (kb/Work PB3989).
      *>
      *> EVERY EXPECTED VALUE IS COMPUTED FROM THAT DETERMINATION:
      *> P2: 1003 / 4 = 250.75, truncated 250: B gets 50, R = 3.
      *> P3: -1003 / 4 = -250.75, truncated -250: SB gets -50, SR = -3.
      *> P4: 1000.5 / 7 = 142.92..., truncated at scale 1 142.9: Q1 gets
      *> 2.9; 1000.5 - 142.9 * 7 = 0.20.
      *> P6: 333 / 1 = 333 into PIC 9: Q6 gets 3; 333 - 333 * 1 = 0.
      *> N1: NOT ON SIZE ERROR alone: C keeps 11, RC keeps 777, F=-.
      *> S1: ON SIZE ERROR: D keeps 11, RX keeps 777, F=S (rule 6 c).
      *> B1: 1003 / 3 truncated 334 into a BINARY-CHAR UNSIGNED: the
      *> container residue 334 - 256 = 78; 1003 - 334 * 3 = 1.
      *>
      *> EDITION. ARITHMETIC IS STANDARD-DECIMAL is the 2014 clause of
      *> the OPTIONS paragraph; the version matrix owns the gate below.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3975SDIDI.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B     PIC 99 VALUE 11.
       01 R3    PIC 999 VALUE 777.
       01 SB    PIC S99 VALUE 11.
       01 SR    PIC S999 VALUE 777.
       01 SBE   PIC -99.
       01 SRE   PIC -999.
       01 Q1    PIC 9V9 VALUE 1.1.
       01 R1    PIC 9V99 VALUE 7.77.
       01 Q1E   PIC 9.9.
       01 R1E   PIC 9.99.
       01 Q6    PIC 9 VALUE 7.
       01 R6    PIC 99 VALUE 77.
       01 C     PIC 99 VALUE 11.
       01 RC    PIC 999 VALUE 777.
       01 D     PIC 99 VALUE 11.
       01 RX    PIC 999 VALUE 777.
       01 QB    USAGE BINARY-CHAR UNSIGNED VALUE 7.
       01 RB    PIC 999 VALUE 777.
       01 QBD   PIC 999.
       01 F     PIC X VALUE "-".
       PROCEDURE DIVISION.
           DIVIDE 1003 BY 4 GIVING B REMAINDER R3.
           DISPLAY "P2 B=" B " R=" R3.
           DIVIDE -1003 BY 4 GIVING SB REMAINDER SR.
           MOVE SB TO SBE.
           MOVE SR TO SRE.
           DISPLAY "P3 SB=" SBE " SR=" SRE.
           DIVIDE 7 INTO 1000.5 GIVING Q1 REMAINDER R1.
           MOVE Q1 TO Q1E.
           MOVE R1 TO R1E.
           DISPLAY "P4 Q1=" Q1E " R1=" R1E.
           DIVIDE 333 BY 1 GIVING Q6 REMAINDER R6.
           DISPLAY "P6 Q6=" Q6 " R6=" R6.
           MOVE "-" TO F.
           DIVIDE 1003 BY 4 GIVING C REMAINDER RC
               NOT ON SIZE ERROR MOVE "N" TO F
           END-DIVIDE.
           DISPLAY "N1 C=" C " R=" RC " F=" F.
           MOVE "-" TO F.
           DIVIDE 1003 BY 4 GIVING D REMAINDER RX
               ON SIZE ERROR MOVE "S" TO F
           END-DIVIDE.
           DISPLAY "S1 D=" D " R=" RX " F=" F.
           DIVIDE 1003 BY 3 GIVING QB REMAINDER RB.
           MOVE QB TO QBD.
           DISPLAY "B1 Q=" QBD " R=" RB.
           GOBACK.
       END PROGRAM PB3975SDIDI.
      *>--- test
      *> id: pb4640_remainder_after_quotient_past_34_digits
      *> rules: [GR-14.9.12.4-6, GR-14.9.12.4-7, DOC-A.1-70, DOC-A.1-123]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> PB4640 - DIVIDE ... GIVING identifier-3 REMAINDER identifier-4
      *> under NATIVE arithmetic when the QUOTIENT has more than 34
      *> digits.
      *>
      *> ISO 14.9.12.4 rule 7: "When native arithmetic is in effect,
      *> the remainder is the result of multiplying the subsidiary
      *> quotient and the divisor and subtracting the product from the
      *> dividend" (cite.py: OK 14.9.12.4). Rule 6 c): the subsidiary
      *> quotient is "derived from the quotient by truncation of digits
      *> at the least significant end and that has the same number of
      *> digits and the same decimal point location as the data item
      *> referenced by identifier-3" (cite.py: OK 14.9.12.4), so it has
      *> identifier-3's scale and every integer digit the quotient has.
      *> Native arithmetic is the implementor's (8.8.1.3: cite.py: OK
      *> 8.8.1.3); CLAUDE.md rule 1 sends that latitude to GnuCOBOL,
      *> whose cob_div_quotient and cob_div_remainder work on the exact
      *> decimal. A quotient past identifier-3 is a size error; with no
      *> SIZE ERROR phrase and checking not enabled, DOC-A.1-70 stores
      *> the remainder anyway (GnuCOBOL 3.2), and with a phrase the
      *> remainder keeps its value (14.9.12.4 6 c).
      *>
      *> The subsidiary quotient was the final-transfer quotient, held
      *> to the 34 digits of the standard-decimal intermediate,
      *> truncated: a 42-digit quotient lost its low-order 8 digits and
      *> the remainder was the dividend less a quotient that was too
      *> small, 99999999994 where 320 is owed.
      *>
      *> EXPECTED VALUES, DERIVED (Python integers) from A = 10**15 - 1
      *> and N = A*A*A + 4321 =
      *>   999999999999997000000000000003000000000004320 (45 digits):
      *>   BY1000 N / 1000 = 42 digits, a size error at PIC S9(18);
      *>          the subsidiary quotient is N // 1000 and the
      *>          remainder N - (N // 1000) * 1000 = 320.
      *>   ROUND  the same with ROUNDED on identifier-3: the
      *>          subsidiary quotient is still the truncated one: 320.
      *>   BY7    N - (N // 7) * 7 = 1 (N / 7 has 45 digits).
      *>   FRAC   N / 0.07 truncated at one place is N * 1000 // 7 in
      *>          tenths; N less that quotient times 0.07 is 0.006 in
      *>          a PIC S9(18)V999 identifier-4: 0.006.
      *>   NEG    the negative dividend -N: the truncation is toward
      *>          zero and the remainder takes the dividend's sign:
      *>          -320.
      *>   PHRASE ON SIZE ERROR on the same statement as BY1000:
      *>          identifier-4 keeps its value, 5, and the phrase
      *>          runs (14.9.12.4 6 c).
      *>   FIT    N / A = A*A, remainder 4321 (N = A * (A*A) + 4321
      *>          with 4321 < A): the quotient has 30 digits and fits
      *>          PIC S9(31), so there is no size error, the NOT ON
      *>          SIZE ERROR phrase runs, Q31 = A*A =
      *>          999999999999998000000000000001 and the remainder is
      *>          4321.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4640REMQUOT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A    PIC 9(18) VALUE 999999999999999.
       01 Q    PIC S9(18).
       01 R    PIC S9(18).
       01 Q1   PIC S9(18)V9.
       01 R1   PIC S9(18)V999.
       01 Q31  PIC S9(31).
       01 R31  PIC S9(18).
       01 E1   PIC -(18)9.
       01 E3   PIC -(18)9.9(3).
       01 E31  PIC -(31)9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DIVIDE FUNCTION ABS (A * A * A + 4321) BY 1000
               GIVING Q REMAINDER R
           MOVE R TO E1
           DISPLAY "BY1000 " E1
           DIVIDE FUNCTION ABS (A * A * A + 4321) BY 1000
               GIVING Q ROUNDED REMAINDER R
           MOVE R TO E1
           DISPLAY "ROUND  " E1
           DIVIDE FUNCTION ABS (A * A * A + 4321) BY 7
               GIVING Q REMAINDER R
           MOVE R TO E1
           DISPLAY "BY7    " E1
           DIVIDE FUNCTION ABS (A * A * A + 4321) BY 0.07
               GIVING Q1 REMAINDER R1
           MOVE R1 TO E3
           DISPLAY "FRAC   " E3
           DIVIDE FUNCTION INTEGER (0 - A * A * A - 4321) BY 1000
               GIVING Q REMAINDER R
           MOVE R TO E1
           DISPLAY "NEG    " E1
           MOVE 5 TO R
           DIVIDE FUNCTION ABS (A * A * A + 4321) BY 1000
               GIVING Q REMAINDER R
               ON SIZE ERROR DISPLAY "PHRASE SIZE ERROR"
           END-DIVIDE
           MOVE R TO E1
           DISPLAY "PHRASE " E1
           DIVIDE FUNCTION ABS (A * A * A + 4321) BY A
               GIVING Q31 REMAINDER R31
               ON SIZE ERROR DISPLAY "FIT    SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "FIT    NO SIZE ERROR"
           END-DIVIDE
           MOVE Q31 TO E31
           DISPLAY "FITQ   " E31
           MOVE R31 TO E1
           DISPLAY "FITR   " E1
           GOBACK.
       END PROGRAM PB4640REMQUOT.
      *>--- test
      *> id: pb155-add-edited-operand
      *> rules: [SR-14.9.12.3-1]
      *> portable: unverified
      *>---
      *> ISO 14.9.2.3 SR2 / 8.8.1.1: an arithmetic operand shall be a
      *> NUMERIC data item. An alphanumeric-edited item (category
      *> alphanumeric-edited, class alphanumeric - 8.5.2.1 Table 2) is
      *> not one; the old screen's `EditMask: null` pattern let it slip
      *> and digit-decode under STRICT (kb/Work PB155).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB155N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 XE PIC XXBXX VALUE "AB CD".
       01 N PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       MAIN.
           ADD XE TO N
           STOP RUN.
      *>--- test
      *> id: pb155-divide-into-alpha
      *> rules: [SR-14.9.12.3-1]
      *> portable: unverified
      *>---
      *> ISO 14.9.12.3 SR1: DIVIDE's in-place INTO receiver shall be an
      *> elementary data item of category NUMERIC. The ONE receiving
      *> chokepoint (ScreenResultant, kb/Work PB128) enforces it; this
      *> pins the DIVIDE-shaped call site (editedOk:false citing SR1) -
      *> the batch-8 adjudication read ResolveReceiving alone and
      *> recorded the half as unenforced (kb/Work PB155).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB155N8.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ALPHA-ITEM PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           DIVIDE 2 INTO ALPHA-ITEM
           STOP RUN.
      *>--- test
      *> id: pb155-divide-figurative
      *> rules: [SR-14.9.12.3-3]
      *> portable: unverified
      *>---
      *> ISO 8.8.1.1: ZERO is the only figurative constant admitted in
      *> an arithmetic expression (14.9.12.3 SR3's literal slots ride
      *> the same funnel). SPACE bound to a bare error node with NO
      *> diagnostic and surfaced as a RUNTIME NotImplemented - the
      *> wrong stage (kb/Work PB155).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB155N7.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4) VALUE 8.
       PROCEDURE DIVISION.
       MAIN.
           DIVIDE SPACE INTO N
           STOP RUN.
      *>--- test
      *> id: pb155-divide-composite-edited
      *> rules: [SR-14.9.12.3-4]
      *> portable: unverified
      *>---
      *> ISO 14.9.12.3 SR4: the DIVIDE composite of operands is ALL
      *> operands excluding only the REMAINDER item - the numeric-edited
      *> GIVING quotient (SR2-admitted) IS a composite member. E is a
      *> LEGAL 31-digit-position picture (2 integer + 29 fraction);
      *> superimposed with A's 18 integer digits the composite spans
      *> 18 + 29 = 47 > 31 (14.7.7 r2a). The old Category==Numeric
      *> filter dropped E and this compiled clean (kb/Work PB155).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB155N3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(18) VALUE 100.
       01 B PIC 9(4) VALUE 7.
       01 E PIC Z9.9(29).
       PROCEDURE DIVISION.
       MAIN.
           DIVIDE A BY B GIVING E
           STOP RUN.
