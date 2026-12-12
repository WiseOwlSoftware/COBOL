*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb6366-index-subscript-decimal-literal
*> rules: [FMT-8.4.2.3.2]
*> portable: unverified
*>---
      *> kb/Work PB6366 (refusal witness of PB6292, one bad shape per program). ISO 8.4.2.3.2 writes a subscript as
      *> ALL, arithmetic-expression-1, or index-name-1 [ { + | - } integer-1 ] (the 2002 and 2014 texts the same).
      *> An index-name is no operand of arithmetic-expression-1 (8.8.1.1 names identifiers of numeric data items,
      *> numeric literals and ZERO), so T (IX + 1.0), an index-name plus a non-integer literal,
      *> is neither the whole subscript nor index-name-1 { + | - } integer-1: COBOL1637 at 2002, 2014 and 2023.
      *> The program holds this ONE bad subscript, so the refusal cannot be met by a screen of another shape.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6366H.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TB.
          05 T PIC 9 OCCURS 10 TIMES INDEXED BY IX.
       01 J PIC 9 VALUE 1.
       01 R PIC 9.
       PROCEDURE DIVISION.
           SET IX TO 2.
           MOVE T (IX + 1.0) TO R.
           STOP RUN.
*>--- test
*> id: pb6366-index-subscript-multiplied
*> rules: [FMT-8.4.2.3.2]
*> portable: unverified
*>---
      *> kb/Work PB6366 (refusal witness of PB6292, one bad shape per program). ISO 8.4.2.3.2 writes a subscript as
      *> ALL, arithmetic-expression-1, or index-name-1 [ { + | - } integer-1 ] (the 2002 and 2014 texts the same).
      *> An index-name is no operand of arithmetic-expression-1 (8.8.1.1 names identifiers of numeric data items,
      *> numeric literals and ZERO), so T (IX * 2), an index-name as a multiplier,
      *> is neither the whole subscript nor index-name-1 { + | - } integer-1: COBOL1637 at 2002, 2014 and 2023.
      *> The program holds this ONE bad subscript, so the refusal cannot be met by a screen of another shape.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6366A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TB.
          05 T PIC 9 OCCURS 10 TIMES INDEXED BY IX.
       01 J PIC 9 VALUE 1.
       01 R PIC 9.
       PROCEDURE DIVISION.
           SET IX TO 2.
           MOVE T (IX * 2) TO R.
           STOP RUN.
*>--- test
*> id: pb6366-index-subscript-negated
*> rules: [FMT-8.4.2.3.2]
*> portable: unverified
*>---
      *> kb/Work PB6366 (refusal witness of PB6292, one bad shape per program). ISO 8.4.2.3.2 writes a subscript as
      *> ALL, arithmetic-expression-1, or index-name-1 [ { + | - } integer-1 ] (the 2002 and 2014 texts the same).
      *> An index-name is no operand of arithmetic-expression-1 (8.8.1.1 names identifiers of numeric data items,
      *> numeric literals and ZERO), so T (- IX), a negated index-name,
      *> is neither the whole subscript nor index-name-1 { + | - } integer-1: COBOL1637 at 2002, 2014 and 2023.
      *> The program holds this ONE bad subscript, so the refusal cannot be met by a screen of another shape.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6366E.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TB.
          05 T PIC 9 OCCURS 10 TIMES INDEXED BY IX.
       01 J PIC 9 VALUE 1.
       01 R PIC 9.
       PROCEDURE DIVISION.
           SET IX TO 2.
           MOVE T (- IX) TO R.
           STOP RUN.
*>--- test
*> id: pb6366-index-subscript-parenthesized
*> rules: [FMT-8.4.2.3.2]
*> portable: unverified
*>---
      *> kb/Work PB6366 (refusal witness of PB6292, one bad shape per program). ISO 8.4.2.3.2 writes a subscript as
      *> ALL, arithmetic-expression-1, or index-name-1 [ { + | - } integer-1 ] (the 2002 and 2014 texts the same).
      *> An index-name is no operand of arithmetic-expression-1 (8.8.1.1 names identifiers of numeric data items,
      *> numeric literals and ZERO), so T ((IX)), a parenthesized index-name,
      *> is neither the whole subscript nor index-name-1 { + | - } integer-1: COBOL1637 at 2002, 2014 and 2023.
      *> The program holds this ONE bad subscript, so the refusal cannot be met by a screen of another shape.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6366F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TB.
          05 T PIC 9 OCCURS 10 TIMES INDEXED BY IX.
       01 J PIC 9 VALUE 1.
       01 R PIC 9.
       PROCEDURE DIVISION.
           SET IX TO 2.
           MOVE T ((IX)) TO R.
           STOP RUN.
*>--- test
*> id: pb6366-index-subscript-power
*> rules: [FMT-8.4.2.3.2]
*> portable: unverified
*>---
      *> kb/Work PB6366 (refusal witness of PB6292, one bad shape per program). ISO 8.4.2.3.2 writes a subscript as
      *> ALL, arithmetic-expression-1, or index-name-1 [ { + | - } integer-1 ] (the 2002 and 2014 texts the same).
      *> An index-name is no operand of arithmetic-expression-1 (8.8.1.1 names identifiers of numeric data items,
      *> numeric literals and ZERO), so T (IX ** 2), an index-name as the base of **,
      *> is neither the whole subscript nor index-name-1 { + | - } integer-1: COBOL1637 at 2002, 2014 and 2023.
      *> The program holds this ONE bad subscript, so the refusal cannot be met by a screen of another shape.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6366D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TB.
          05 T PIC 9 OCCURS 10 TIMES INDEXED BY IX.
       01 J PIC 9 VALUE 1.
       01 R PIC 9.
       PROCEDURE DIVISION.
           SET IX TO 2.
           MOVE T (IX ** 2) TO R.
           STOP RUN.
*>--- test
*> id: pb6366-index-subscript-sum-left
*> rules: [FMT-8.4.2.3.2]
*> portable: unverified
*>---
      *> kb/Work PB6366 (refusal witness of PB6292, one bad shape per program). ISO 8.4.2.3.2 writes a subscript as
      *> ALL, arithmetic-expression-1, or index-name-1 [ { + | - } integer-1 ] (the 2002 and 2014 texts the same).
      *> An index-name is no operand of arithmetic-expression-1 (8.8.1.1 names identifiers of numeric data items,
      *> numeric literals and ZERO), so T (IX + J), an index-name beside a data-name,
      *> is neither the whole subscript nor index-name-1 { + | - } integer-1: COBOL1637 at 2002, 2014 and 2023.
      *> The program holds this ONE bad subscript, so the refusal cannot be met by a screen of another shape.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6366C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TB.
          05 T PIC 9 OCCURS 10 TIMES INDEXED BY IX.
       01 J PIC 9 VALUE 1.
       01 R PIC 9.
       PROCEDURE DIVISION.
           SET IX TO 2.
           MOVE T (IX + J) TO R.
           STOP RUN.
*>--- test
*> id: pb6366-index-subscript-sum-right
*> rules: [FMT-8.4.2.3.2]
*> portable: unverified
*>---
      *> kb/Work PB6366 (refusal witness of PB6292, one bad shape per program). ISO 8.4.2.3.2 writes a subscript as
      *> ALL, arithmetic-expression-1, or index-name-1 [ { + | - } integer-1 ] (the 2002 and 2014 texts the same).
      *> An index-name is no operand of arithmetic-expression-1 (8.8.1.1 names identifiers of numeric data items,
      *> numeric literals and ZERO), so T (J + IX), an index-name as the right operand of a sum,
      *> is neither the whole subscript nor index-name-1 { + | - } integer-1: COBOL1637 at 2002, 2014 and 2023.
      *> The program holds this ONE bad subscript, so the refusal cannot be met by a screen of another shape.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6366B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TB.
          05 T PIC 9 OCCURS 10 TIMES INDEXED BY IX.
       01 J PIC 9 VALUE 1.
       01 R PIC 9.
       PROCEDURE DIVISION.
           SET IX TO 2.
           MOVE T (J + IX) TO R.
           STOP RUN.
*>--- test
*> id: pb6366-index-subscript-two-integers
*> rules: [FMT-8.4.2.3.2]
*> portable: unverified
*>---
      *> kb/Work PB6366 (refusal witness of PB6292, one bad shape per program). ISO 8.4.2.3.2 writes a subscript as
      *> ALL, arithmetic-expression-1, or index-name-1 [ { + | - } integer-1 ] (the 2002 and 2014 texts the same).
      *> An index-name is no operand of arithmetic-expression-1 (8.8.1.1 names identifiers of numeric data items,
      *> numeric literals and ZERO), so T (IX + 1 + 1), an index-name with two additions,
      *> is neither the whole subscript nor index-name-1 { + | - } integer-1: COBOL1637 at 2002, 2014 and 2023.
      *> The program holds this ONE bad subscript, so the refusal cannot be met by a screen of another shape.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6366G.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TB.
          05 T PIC 9 OCCURS 10 TIMES INDEXED BY IX.
       01 J PIC 9 VALUE 1.
       01 R PIC 9.
       PROCEDURE DIVISION.
           SET IX TO 2.
           MOVE T (IX + 1 + 1) TO R.
           STOP RUN.
*>--- test
*> id: pb6292_index_name_subscript_forms
*> rules: [FMT-8.4.2.3.2, GR-8.4.2.3.4-1]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB6292 - the LEGAL subscript shapes around an index-name, the control of its refusal
      *> (pb6292-index-name-compound-subscript). ISO 8.4.2.3.2 writes a subscript as ALL, arithmetic-expression-1,
      *> or index-name-1 [ { + | - } integer-1 ] (the same three alternatives in the 2002 and 2014 texts).
      *> GR1c: "If index-name-1 is specified, the subscript is the occurrence number represented by
      *> the value of the index referenced by index-name-1 modified by integer-1, if specified." (cite.py OK,
      *> §2023:8.4.2.3.4 GR1c; §2002:8.4.1.2.3 GR1c; §2014:8.4.1.2.3 GR1c). 8.8.1.1: "An arithmetic expression may be
      *> an identifier referencing a numeric data item, a numeric literal, the figurative constant ZERO" (cite.py
      *> OK) - a data-name is an operand of arithmetic-expression-1, an index-name is not.
      *> Expected values, DERIVED: T holds the digits 1 to 9 in occurrence order, so T (n) is n. IX is set to 3.
      *>   A  T (IX)          index-name-1 alone                 occurrence 3 -> 3
      *>   B  T (IX + 1)      index-name-1 + integer-1           occurrence 4 -> 4
      *>   C  T (IX - 1)      index-name-1 - integer-1           occurrence 2 -> 2
      *>   D  T (J * 2)       arithmetic-expression-1, J = 2     occurrence 4 -> 4
      *>   E  T (J + 1)       arithmetic-expression-1            occurrence 3 -> 3
      *>   F  T (J + 2 * 2)   arithmetic-expression-1            occurrence 6 -> 6
      *> WHY EACH LEG FAILS. A screen that refused every subscript naming an index-name would fail A to C; a
      *> screen that admitted an index-name only beside a data-name would still pass them, which is why the
      *> refusal test is separate. D to F fail a screen that confuses the data-name J with an index-name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6292LEGAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TB-IMAGE PIC X(9) VALUE "123456789".
       01 TB REDEFINES TB-IMAGE.
          05 T PIC 9 OCCURS 9 TIMES INDEXED BY IX.
       01 J PIC 9 VALUE 2.
       PROCEDURE DIVISION.
           SET IX TO 3.
           DISPLAY "A=" T (IX).
           DISPLAY "B=" T (IX + 1).
           DISPLAY "C=" T (IX - 1).
           DISPLAY "D=" T (J * 2).
           DISPLAY "E=" T (J + 1).
           DISPLAY "F=" T (J + 2 * 2).
           GOBACK.
END PROGRAM PB6292LEGAL.
*>--- test
*> id: pb62_all_subscript_runtime_ranges
*> rules: [GR-8.4.2.3.4-1, AR-15.3-14, RV-15.61.4-1, RV-15.61.4-2, RV-15.61.4-3, RV-15.88.4-1, FMT-8.4.2.3.2, FMT-15.21.2, FMT-15.60.2, FMT-15.61.2, FMT-15.62.2, FMT-15.76.2, FMT-15.88.2]
*> accept: [2023]
*> portable: unverified
*>---
      *> PB62 - the ALL subscript in an intrinsic argument (15.3): "When ALL is specified as a subscript, the
      *> effect is as if each table element associated with that subscript position were specified", left to
      *> right with the rightmost ALL varying fastest - and its THREE ranges: a fixed OCCURS count; "If the ALL
      *> subscript is associated with a data item described with an OCCURS DEPENDING ON clause, the range of
      *> values is determined by the object of the OCCURS DEPENDING ON clause"; "If the subscript ALL is
      *> specified for a dynamic-capacity table, the range of values of the subscript is from 1 to the current
      *> capacity of the table". Before PB62 the expansion happened at BIND time by the OCCURS count: an ODO
      *> table staged loud at run time and a dynamic-capacity table did not bind at all. Every value below is
      *> derived from the returned-value rules over the CURRENT occurrences.
      *> ODO (WS-N = 3; 1.00 5.00 9.00): MEAN 15/3 = 5 (15.60.4 r1c); MEDIAN the middle of the sorted list = 5
      *>   (15.61.4 r1); MIDRANGE (1+9)/2 = 5 (15.62.4); RANGE 9-1 = 8 (15.76.4); SUM 15 (15.88.4); MAX 9;
      *>   ORD-MAX 3 (15.71.4 - the position of the greatest); then WS-N = 4 adds 2.00: MEDIAN's EVEN branch
      *>   (2+5)/2 = 3.5 (15.61.4 r2), MEAN 17/4 = 4.25.
      *> MIXED: two ALL arguments and a written one enumerate in source order: 7+8+9 + 1+5+9 = 39.
      *> DYN: a dynamic-capacity table at capacity 3 (10 20 30): SUM 60, MIDRANGE 20.
      *> ALLALL / 2ALL / ALL3: a two-level table (rows 1..2 x cols 1..3 holding 1..6): ALL ALL = 21 with the
      *>   rightmost ALL varying fastest (ORD-MAX = 6, the sixth implicit specification, value 6); a fixed
      *>   outer subscript with an inner ALL = 4+5+6 = 15; an outer ALL with a fixed inner = 3+6 = 9.
      *> S*: the string body over an ODO ALL - MAX "xyz", MIN "abc", ORD-MIN 1 (15.59.4 / 15.63.4 / 15.72.4).
      *> NEST: a dynamic-capacity table NESTED in a fixed table has a capacity PER OUTER OCCURRENCE (ND(1 ..)
      *>   holds 1 2, ND(2 ..) holds 3): SUM(ND(ALL ALL)) = 6 - each inner range is read for its outer index.
      *> PV: PRESENT-VALUE(RT AM(ALL)) - the repeated argument-2 over an ODO ALL (15.74.2 `argument-1
      *>   { argument-2 } ...`): 100/1.1 + 200/1.21 + 300/1.331 = 481.5927 (15.74.4).
      *> TRIM/CONCAT: the two string-family formats that repeat an argument - TRIM's 2023 `[ argument-2 ] ...`
      *>   (15.96.2, the figure notes: the ellipsis "denotes repetition of that bracketed portion") over an ODO
      *>   ALL of trim characters x,y: "xxABCDyy" -> "ABCD"; CONCAT (15.18.2 `argument-1, argument-2 ...`) over a
      *>   fixed ALL: "abc" "def" "ghi" -> "abcdefghi", truncated to the 8-character receiver.
      *> CD: FMT-15.21.2's two legs, fixed and pinned here - keyword-omitted CURRENT-DATE (8.4.3.2.3 SR2 under
      *>   FUNCTION ALL INTRINSIC) is the 21-character value (15.21.3), and FUNCTION CURRENT-DATE (1:4) is a
      *>   reference modification of the result (8.4.3.3.3 SR2 - it is alphanumeric): 4.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB62ALLRANGES.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION ALL INTRINSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9 VALUE 3.
       01 ODO.
          05 WS-E PIC S9(4)V99 OCCURS 1 TO 6 TIMES DEPENDING ON WS-N.
       01 FIX.
          05 F PIC 9(2) OCCURS 3 TIMES.
       01 DYN.
          05 D OCCURS DYNAMIC CAPACITY IN CAP PIC 9(3).
       01 TWO.
          05 R OCCURS 2 TIMES.
             10 C PIC 9 OCCURS 3 TIMES.
       01 STR.
          05 S PIC X(3) OCCURS 1 TO 5 DEPENDING ON WS-N.
       01 NEST.
          05 NR OCCURS 2 TIMES.
             10 ND OCCURS DYNAMIC PIC 9.
       01 WS-R PIC S9(4)V9(4).
       01 WS-I PIC 9(4).
       01 WS-A PIC X(3).
       01 RT PIC 9V99 VALUE 0.10.
       01 AM-GRP.
          05 AM PIC 9(3) OCCURS 1 TO 4 DEPENDING ON WS-N.
       01 TC-GRP.
          05 TC PIC X OCCURS 1 TO 3 DEPENDING ON WS-N.
       01 X8 PIC X(8) VALUE "xxABCDyy".
       01 W.
          05 WD PIC X(3) OCCURS 3 TIMES.
       01 R8 PIC X(8).
       PROCEDURE DIVISION.
           MOVE 1.00 TO WS-E(1) MOVE 5.00 TO WS-E(2) MOVE 9.00 TO WS-E(3)
           COMPUTE WS-R = MEAN(WS-E(ALL))      DISPLAY "MEAN=" WS-R
           COMPUTE WS-R = MEDIAN(WS-E(ALL))    DISPLAY "MEDIAN=" WS-R
           COMPUTE WS-R = MIDRANGE(WS-E(ALL))  DISPLAY "MIDRANGE=" WS-R
           COMPUTE WS-R = RANGE(WS-E(ALL))     DISPLAY "RANGE=" WS-R
           COMPUTE WS-R = SUM(WS-E(ALL))       DISPLAY "SUM=" WS-R
           COMPUTE WS-R = MAX(WS-E(ALL))       DISPLAY "MAX=" WS-R
           COMPUTE WS-I = ORD-MAX(WS-E(ALL))   DISPLAY "ORDMAX=" WS-I
           MOVE 4 TO WS-N MOVE 2.00 TO WS-E(4)
           COMPUTE WS-R = MEDIAN(WS-E(ALL))    DISPLAY "MEDIAN4=" WS-R
           COMPUTE WS-R = MEAN(WS-E(ALL))      DISPLAY "MEAN4=" WS-R
           MOVE 3 TO WS-N
           MOVE 7 TO F(1) MOVE 8 TO F(2) MOVE 9 TO F(3)
           COMPUTE WS-R = SUM(F(ALL) WS-E(ALL)) DISPLAY "MIXED=" WS-R
           SET CAP TO 3 MOVE 10 TO D(1) MOVE 20 TO D(2) MOVE 30 TO D(3)
           COMPUTE WS-R = SUM(D(ALL))           DISPLAY "DYN3=" WS-R
           COMPUTE WS-R = MIDRANGE(D(ALL))      DISPLAY "DYNMID=" WS-R
           MOVE 1 TO C(1 1) MOVE 2 TO C(1 2) MOVE 3 TO C(1 3)
           MOVE 4 TO C(2 1) MOVE 5 TO C(2 2) MOVE 6 TO C(2 3)
           COMPUTE WS-R = SUM(C(ALL ALL))       DISPLAY "ALLALL=" WS-R
           COMPUTE WS-R = SUM(C(2 ALL))         DISPLAY "2ALL=" WS-R
           COMPUTE WS-R = SUM(C(ALL 3))         DISPLAY "ALL3=" WS-R
           COMPUTE WS-I = ORD-MAX(C(ALL ALL))   DISPLAY "ORDALLALL=" WS-I
           MOVE "abc" TO S(1) MOVE "xyz" TO S(2) MOVE "mno" TO S(3)
           MOVE MAX(S(ALL)) TO WS-A             DISPLAY "SMAX=" WS-A
           MOVE MIN(S(ALL)) TO WS-A             DISPLAY "SMIN=" WS-A
           COMPUTE WS-I = ORD-MIN(S(ALL))       DISPLAY "SORDMIN=" WS-I
           MOVE 1 TO ND(1 1) MOVE 2 TO ND(1 2) MOVE 3 TO ND(2 1)
           COMPUTE WS-R = SUM(ND(ALL ALL))      DISPLAY "NEST=" WS-R
           MOVE 100 TO AM(1) MOVE 200 TO AM(2) MOVE 300 TO AM(3)
           COMPUTE WS-R = PRESENT-VALUE(RT AM(ALL)) DISPLAY "PV=" WS-R
           MOVE 2 TO WS-N MOVE "x" TO TC(1) MOVE "y" TO TC(2)
           MOVE TRIM(X8 TC(ALL)) TO R8              DISPLAY "TRIM=[" R8 "]"
           MOVE "abc" TO WD(1) MOVE "def" TO WD(2) MOVE "ghi" TO WD(3)
           MOVE CONCAT(WD(ALL)) TO R8               DISPLAY "CONCAT=[" R8 "]"
           DISPLAY "CD=" LENGTH(CURRENT-DATE) " " LENGTH(FUNCTION CURRENT-DATE (1:4))
           GOBACK.
       END PROGRAM PB62ALLRANGES.
*>--- test
*> id: pb41_position_not_integer
*> rules: [GR-8.4.2.3.4-1, DOC-A.1-124]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO 8.4.2.3.4 GR1b / 8.4.3.3.4 rule 5)c - THE INTEGRALITY RULE, which is
      *> the reason the two positions carry an exception condition rather than a
      *> truncation (fix-queue PB41 / PB17 D18). GR1b: "If the evaluation of
      *> arithmetic-expression-1 does not result in an integer, the
      *> EC-BOUND-SUBSCRIPT exception condition is set to exist." Rule 5)c says the
      *> same for a leftmost-position or length and names EC-BOUND-REF-MOD - ONE
      *> rule shape, TWO condition names, which is why the position read is
      *> position-aware and not one helper that always says SUBSCRIPT.
      *>
      *> Under CHECKING ON the USE AFTER EXCEPTION CONDITION declarative selects
      *> (14.9.49), reports via FUNCTION EXCEPTION-STATUS (15.33), and RESUME AT
      *> NEXT STATEMENT (14.9.33) continues past the aborted MOVE - so the receiver
      *> keeps its previous content, which is what the AFTER- lines show.
      *>
      *> THE FUNCTION FORMS ARE THE LOAD-BEARING HALF. D18's execution order had
      *> specified the 15.4 temporary as Scale: 0; a scale-0 temp TRUNCATES on the
      *> way in, so FUNCTION SQRT(2) = 1.414... would have silently indexed
      *> occurrence 1 instead of raising, turning legal source into a wrong answer
      *> by the temp's own description. The function's value is tested on its own
      *> carrier BEFORE the integer position is stored (kb/Work PB1890).
       >>TURN EC-BOUND-SUBSCRIPT CHECKING ON
       >>TURN EC-BOUND-REF-MOD CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB41NOTINT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-G.
          05 W-E PIC 9(2) OCCURS 5 TIMES.
       01 W-A PIC X(9) VALUE "ABCDEFGHI".
       01 W-S PIC 9V9 VALUE 2.5.
       01 W-R PIC 9(2) VALUE 77.
       01 W-U PIC X(2) VALUE "??".
       PROCEDURE DIVISION.
       DECLARATIVES.
       H-SUB SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
       H-SUB-P.
           DISPLAY "CAUGHT=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       H-RM SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-REF-MOD.
       H-RM-P.
           DISPLAY "CAUGHT=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           MOVE 22 TO W-E (2).
      *> 1 - a non-integer SCALED DATA-NAME subscript (2.5).
           MOVE W-E (W-S) TO W-R.
           DISPLAY "AFTER-SUB-NAME=" W-R.
      *> 2 - a non-integer NUMERIC FUNCTION subscript (SQRT(2) = 1.414...).
           MOVE W-E (FUNCTION SQRT(2)) TO W-R.
           DISPLAY "AFTER-SUB-FUNC=" W-R.
      *> 3 - a non-integer scaled ref-mod leftmost-position.
           MOVE W-A (W-S:2) TO W-U.
           DISPLAY "AFTER-RM-NAME=[" W-U "]".
      *> 4 - a non-integer FUNCTION ref-mod leftmost-position.
           MOVE W-A (FUNCTION SQRT(2):2) TO W-U.
           DISPLAY "AFTER-RM-FUNC=[" W-U "]".
           GOBACK.
END PROGRAM PB41NOTINT.
*>--- test
*> id: pb170_position_operand_legal_shapes
*> rules: [GR-8.4.2.3.4-1, FMT-8.4.2.3.2]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB170 - the REGRESSION FLOOR for the resolver's operand-class
      *> screen, because that screen sits on the ONE code path every subscript and
      *> reference-modification in the corpus takes. Each line is a shape a
      *> previous fix-queue item had to establish, and every one must keep its
      *> value: an integer item, a SCALED item (PB41 - the position is the VALUE
      *> 2.0, not the stored 20), an index-name, ZERO + 1 (PB50 - 8.8.1.1 admits
      *> the figurative), an integer constant-name (13.10.3 SR2), a
      *> function-identifier (D18/PB17), ** and a decimal literal (PB42), a
      *> quotient (PB136), and a ref-mod bound over an integer item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB170SHAPES.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-I  PIC 9(2) VALUE 2.
       01 W-S  PIC 9V9  VALUE 2.0.
       01 W-A  PIC 9(2) VALUE 3.
       01 W-B  PIC 9(2) VALUE 1.
       01 W-W  PIC X(5) VALUE "ABCDE".
       01 W-R  PIC X.
       01 W-R2 PIC X(2).
       01 K-TWO CONSTANT AS 2.
       01 T.
          05 E PIC X OCCURS 4 TIMES INDEXED BY IX.
       PROCEDURE DIVISION.
       MAIN.
           MOVE "ABCD" TO T
           SET IX TO 3
           MOVE E(W-I)                TO W-R
           DISPLAY "INT=" W-R
           MOVE E(W-S)                TO W-R
           DISPLAY "SCALED=" W-R
           MOVE E(IX)                 TO W-R
           DISPLAY "INDEX=" W-R
           MOVE E(ZERO + 1)           TO W-R
           DISPLAY "ZERO=" W-R
           MOVE E(K-TWO)              TO W-R
           DISPLAY "CONST=" W-R
           MOVE E(FUNCTION INTEGER(3)) TO W-R
           DISPLAY "FUNC=" W-R
           MOVE E(W-B ** 2)           TO W-R
           DISPLAY "POWER=" W-R
           MOVE E(2.0)                TO W-R
           DISPLAY "DEC=" W-R
           MOVE E((W-A + W-B) / 2)    TO W-R
           DISPLAY "QUOT=" W-R
           MOVE W-W(W-I:2)            TO W-R2
           DISPLAY "REFMOD=" W-R2
           GOBACK.
END PROGRAM PB170SHAPES.
