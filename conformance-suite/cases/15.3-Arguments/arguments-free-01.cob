*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb124-numval-alphabetic
*> rules: [AR-15.3-1]
*> portable: unverified
*>---
      *> ISO 15.67.3 r1 admits "an alphanumeric or national literal or data item" - Table 2's closing
      *> sentence ("refers to the CATEGORY unless class is specifically indicated") settles that against a
      *> PIC A item, whose category is ALPHABETIC (8.5.2.2) and whose class is Table 2's own distinct first
      *> row. The old classifier folded PIC A into alphanumeric and admitted it at every category-worded
      *> position (kb/Work PB124 wave 5, AR-15.3-1's measured over-admission).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB124NG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AL PIC A(5) VALUE "abc".
       01 R PIC 9(4).
       01 RS PIC X(10).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION NUMVAL(AL)
           STOP RUN.
*>--- test
*> id: pb124_alphabetic_class
*> rules: [AR-15.3-1]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB124 wave 5 (AR-15.3-1) — class ALPHABETIC is Table 2's own first row, distinct from
      *> alphanumeric. The CLASS-worded rules admit it: UPPER-CASE (15.97.3 r1 "class alphabetic,
      *> alphanumeric, or national"), TRIM (15.96.3 r1; r2's cross rule pairs class-alphabetic argument-1
      *> with an ALPHANUMERIC argument-2 by its own two-block wording), MAX (15.59.3 r2: "mixing of
      *> arguments of alphabetic and alphanumeric classes is allowed" — the standard's own exception), ORD
      *> (15.70.3 r1; 8.4.3.3.4 GR6 keeps the ref-mod's class). The CATEGORY-worded rules reject it — the
      *> negatives pb124-numval-alphabetic / pb124-formatted-alphabetic pin that side. Values hand-derived:
      *> UPPER-CASE("abc") = "ABC"; TRIM strips nothing ('c' guards no edge of "abc  "); MAX picks "zz" over
      *> "abc" in the native collating sequence; ORD("a") = 98 (ORD("A") = 66 convention, 'a' = 97 + 1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB124AC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AL PIC A(5) VALUE "abc".
       01 R PIC 9(4).
       01 RS PIC X(8).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION UPPER-CASE(AL) TO RS
           IF RS = "ABC     " DISPLAY "UC OK" ELSE DISPLAY "UC BAD [" RS "]"
           END-IF
           MOVE FUNCTION TRIM(AL "c") TO RS
           IF RS = "abc     " DISPLAY "TR OK" ELSE DISPLAY "TR BAD [" RS "]"
           END-IF
           MOVE FUNCTION MAX(AL "zz") TO RS
           IF RS(1:2) = "zz" DISPLAY "MX OK" ELSE DISPLAY "MX BAD [" RS "]"
           END-IF
           COMPUTE R = FUNCTION ORD(AL(1:1))
           IF R = 98 DISPLAY "OR OK" ELSE DISPLAY "OR BAD " R END-IF
           GOBACK.
END PROGRAM PB124AC.
*>--- test
*> id: pb59-concat-alphabetic-to-boolean
*> rules: [AR-15.3-1]
*> portable: unverified
*>---
      *> ISO 15.18.4 r3: "if argument-1 is usage display, then if argument-1 and
      *> all argument-2 are of class alphabetic, the function will return an
      *> ALPHABETIC value" - and 14.9.25.3 Table 16's Alphabetic row makes a
      *> boolean receiver "No". The result CATEGORY stays alphanumeric (the
      *> PIC A fold); the alphabetic-ness rides the BoundIntrinsicCall rider that
      *> only Table 16 consumes (PB59 family 7 / RV-15.18.4-3). CONCAT of two
      *> plain PIC X items into the same receiver is admitted - the r3
      *> "otherwise" arm - so this is the discriminating half of the pair.
      *> (2023 only: CONCAT itself is a 2023 function; below 2023 the program is
      *> rejected for the function, not for this rule.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB59NEGCAB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A1 PIC A(2) VALUE "AB".
       01 WS-A2 PIC A(2) VALUE "CD".
       01 WS-B  PIC 1(4).
       PROCEDURE DIVISION.
           MOVE FUNCTION CONCAT(WS-A1 WS-A2) TO WS-B
           STOP RUN.
*>--- test
*> id: pb124-formatted-alphabetic
*> rules: [AR-15.3-1, AR-15.38.3-1]
*> portable: unverified
*>---
      *> ISO 15.38.3 r1 (FORMATTED-CURRENT-DATE): the format argument shall be of category alphanumeric or
      *> national - a PIC A item is category alphabetic (8.5.2.2) and Table 21's cell prints no Alph1
      *> (kb/Work PB124 wave 5, AR-15.3-1; the whole FORMATTED-*/NUMVAL/LOCALE-DATE/TIME family rides the
      *> same 't' kind).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB124NG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AL PIC A(5) VALUE "abc".
       01 R PIC 9(4).
       01 RS PIC X(10).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION FORMATTED-CURRENT-DATE(AL) TO RS
           STOP RUN.
*>--- test
*> id: pb48-figurative-all-numeric-argument
*> rules: [AR-15.3-10]
*> portable: unverified
*>---
      *> ISO 8.3.3.6.3 SR1a again, and this time it is the phrase "WITHOUT THE ALL
      *> PHRASE" that decides: where the literal is restricted to a numeric literal
      *> the only figurative constant permitted is ZERO without ALL, so even
      *> ALL "5" - whose characters are digits - is inadmissible. 15.7.3 r1 makes
      *> ABS's argument class numeric.
      *>
      *> The sibling of pb48-figurative-space-numeric-argument, and it failed the
      *> same way: clean compile, then "bound operand 'BoundAllLiteral'" at RUN
      *> TIME. ALL literal-1 is deliberately NOT class-neutral in the screen - it
      *> carries its literal's own class (8.3.3.6.4 GR9), which is what SR1a's
      *> exclusion of the ALL phrase amounts to.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB48NEGALL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC S9(4)V99.
       PROCEDURE DIVISION.
           COMPUTE N = FUNCTION ABS(ALL "5")
           STOP RUN.
*>--- test
*> id: pb48-figurative-space-numeric-argument
*> rules: [AR-15.3-10]
*> portable: unverified
*>---
      *> ISO 8.3.3.6.3 SR1a: "If the literal is restricted to a numeric literal, the
      *> only figurative constant permitted is ZERO (ZEROS, ZEROES) without the ALL
      *> phrase." 8.3.3.6.4 GR5 gives SPACE a CHARACTER reading only - unlike GR4,
      *> which gives ZERO a numeric one as well - and 8.8.1.1 names exactly one
      *> figurative constant among the operands an arithmetic expression may be
      *> built from, which is again ZERO. 15.7.3 r1 requires ABS's argument to be of
      *> class numeric, so SPACE is inadmissible here.
      *>
      *> IT COMPILED CLEAN AND ABORTED AT RUN TIME on "figurative 'S' in a numeric
      *> context" (fix-queue PB48). The class screen classified every operand by the
      *> ONE class it has, and a figurative constant has none - so it fell out of
      *> the screen entirely as "not statically decidable" and fail-open let it
      *> through to the emitter. The screen now asks which classes the operand CAN
      *> present and intersects, which admits ZERO in both families and admits SPACE
      *> in neither numeric one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB48NEGSPACE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC S9(4)V99.
       PROCEDURE DIVISION.
           COMPUTE N = FUNCTION ABS(SPACE)
           STOP RUN.
*>--- test
*> id: pb1-numeric-arg-alphanumeric
*> rules: [AR-15.3-10, AR-15.7.3-1]
*> portable: unverified
*>---
*> ISO 15.3 type 10 - "Numeric. An arithmetic expression or a numeric data item shall be specified."
*> FUNCTION ABS (15.7.3 rule 1: "Argument-1 shall be of class numeric") over an alphanumeric item was
*> accepted silently and coerced through CobolNum.FromAlphanumeric, printing garbage. The catalog row
*> declared ArgKinds "n" the whole time; nothing read it (PB1). --permissive accepts it as a coercion.
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGPB1NUMARGALNUM.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC X(4) VALUE "ABCD".
01 R PIC S9(6)V99.
PROCEDURE DIVISION.
MAIN.
    COMPUTE R = FUNCTION ABS(A).
    STOP RUN.
*>--- test
*> id: pb1-numeric-arg-numeric-edited
*> rules: [AR-15.3-10, AR-15.7.3-1]
*> portable: unverified
*>---
*> ISO 8.5.2.1 Table 2 - NUMERIC-EDITED sits under class ALPHANUMERIC when its usage is display. So a
*> PIC ZZ9.99 item is NOT of class numeric however numeric it looks, and 15.7.3 rule 1 excludes it from
*> FUNCTION ABS. This is the row of Table 2 most easily read the other way, and reading it the other way
*> would silently admit exactly the operand the rule excludes - hence its own fixture.
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGPB1NUMARGEDITED.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 E PIC ZZ9.99 VALUE 12.34.
01 R PIC S9(6)V99.
PROCEDURE DIVISION.
MAIN.
    COMPUTE R = FUNCTION ABS(E).
    STOP RUN.
*>--- test
*> id: pb1-numeric-arg-trig-family
*> rules: [AR-15.3-10, AR-15.8.3-1, AR-15.10.3-1, AR-15.11.3-1]
*> portable: unverified
*>---
*> The §2023:15.3 class screen extended to the batch-2 functions: ACOS §2023:15.8.3 AR1, ASIN §2023:15.10.3 AR1 and
*> ATAN §2023:15.11.3 AR1 each read "Argument-1 shall be of class numeric". Each was enforced only once its
*> function was added to IntrinsicArgumentRules.Verified - a function ABSENT from that table is screened
*> exactly as before, which is what made PB1 safe to land incrementally.
*> (ACOS/ASIN/ATAN are post-85 intrinsics, so 85 rejects these earlier for a different reason.)
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGPB1TRIG.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC X(3) VALUE "abc".
01 R PIC S9(6)V99.
PROCEDURE DIVISION.
MAIN.
    COMPUTE R = FUNCTION ACOS(A).
    COMPUTE R = FUNCTION ASIN(A).
    COMPUTE R = FUNCTION ATAN(A).
    STOP RUN.
*>--- test
*> id: pb1-numeric-arg-family
*> rules: [AR-15.3-10, AR-15.9.3-1, AR-15.74.3-1, AR-15.75.3-1, AR-15.76.3-1]
*> portable: unverified
*>---
*> ISO 15.74.3 r1 (PRESENT-VALUE), 15.75.3 r1 (RANDOM) and 15.76.3 r1 (RANGE) each require class NUMERIC.
*> All three are screened from IntrinsicArgumentRules.Verified but had no fixture of their own, so the rows
*> stood as CONFORMS-but-untested. One fixture covers the family: an alphanumeric operand in each.
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGPB1NUMFAMILY.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC X(3) VALUE "100".
01 R PIC S9(6)V99.
PROCEDURE DIVISION.
MAIN.
    COMPUTE R = FUNCTION PRESENT-VALUE(A 100).
    COMPUTE R = FUNCTION RANDOM(A).
    COMPUTE R = FUNCTION RANGE(A 5).
    STOP RUN.
*>--- test
*> id: standard-compare-unknown-ordering-name
*> rules: [AR-15.3-12, AR-15.85.3-5]
*> portable: unverified
*>---
      *> ISO 15.85.3 rule 5: "Ordering-name-1, if specified, shall be associated with a cultural ordering table
      *> in the ORDER TABLE clause of the SPECIAL-NAMES paragraph." 15.3 argument type 12 says the same from the
      *> argument side: "An ordering-name defined in the SPECIAL-NAMES paragraph shall be specified." And
      *> 12.3.7.3 SR9 makes STANDARD-COMPARE the only place such a name may appear at all.
      *>
      *> The general format (15.85.2) is
      *>     FUNCTION STANDARD-COMPARE ( argument-1 argument-2 [ ordering-name-1 ] [ argument-4 ] )
      *> - two bracketed optionals in a fixed order, no choice indicators, so 5.2.6 makes them POSITIONAL. With
      *> four arguments written both are present, so the third position IS ordering-name-1 and there is no other
      *> reading available: NOSUCH is not associated with any ORDER TABLE clause (this unit declares OT1 and
      *> nothing else), so the reference is a syntax-rule violation, COBOL1663.
      *>
      *> The four-argument form is used deliberately. In the THREE-argument form the third position is either
      *> ordering-name-1 or argument-4, and 15.3 argument type 6 admits "an integer data item" - so a bare word
      *> there that names no ordering table is a legal argument-4 reference to a data-name, and rejecting it as a
      *> bad ordering-name would refuse conforming source.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCUNKORD.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ORDER TABLE OT1 IS "ISO 14651_2020_TABLE1".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-R PIC X.
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION STANDARD-COMPARE("a" "b" NOSUCH 2) TO WS-R.
           DISPLAY "R=[" WS-R "]".
           STOP RUN.
*>--- test
*> id: pb58-concat-pointer
*> rules: [AR-15.3-13]
*> portable: unverified
*>---
      *> PB58 - the argument-screen predicate the class column could not carry. ISO 15.18.3 r1: class alphabetic/alphanumeric/boolean/numeric/national - a USAGE POINTER argument.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGCONCATPOINTER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X3    PIC X(3) VALUE "ABC".
       01 X1    PIC X VALUE "A".
       01 N9    PIC 9(3) VALUE 5.
       01 N9V   PIC 9(3)V99 VALUE 5.5.
       01 S9    PIC S9(3) VALUE 5.
       01 C9    PIC 9(3) COMP VALUE 5.
       01 NAT   PIC N(2) VALUE N"AB".
       01 R     PIC S9(9)V99.
       01 T     PIC 9(4).
       01 A20   PIC X(20).
       01 TDEF  TYPEDEF STRONG.
          05 TF PIC X(2).
       01 SG    TYPE TDEF.
       01 PTR   USAGE POINTER.
       PROCEDURE DIVISION.
           MOVE FUNCTION CONCAT("A" PTR) TO A20.
           STOP RUN.
