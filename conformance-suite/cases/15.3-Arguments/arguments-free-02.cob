*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb124-convert-type-argument
*> rules: [AR-15.3-14]
*> portable: unverified
*>---
      *> Table 21 lists Type1 for CONVERT, but 15.19.3's argument rules and 15.19.4's returned-value rules
      *> define NOTHING for a type-name (a type declaration has neither storage nor a value for any
      *> source-format to read) - a standard-text inconsistency recorded in docs/CONFORMANCE.md. WiseOwl COBOL
      *> rejects with the reason named, not "undefined data-name" (kb/Work PB124 wave 4, AR-15.3-14).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB124NG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TFIX TYPEDEF.
          05 TA PIC X(3).
       01 TVLG TYPEDEF.
          05 TN PIC 9.
          05 TE PIC X OCCURS 1 TO 5 TIMES DEPENDING ON TN.
       01 N PIC 9 VALUE 3.
       01 VLG.
          05 FIXED-PART PIC X(2).
          05 E PIC X OCCURS 1 TO 5 TIMES DEPENDING ON N.
       01 R PIC 9(4).
       01 RS PIC X(8).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION CONVERT(TFIX ANY ANUM HEX) TO RS
           STOP RUN.
*>--- test
*> id: pb124-vlg-function-argument
*> rules: [AR-15.3-14]
*> portable: unverified
*>---
      *> ISO 15.3 (the trailing block): "A variable-length group shall be referenced as an argument to a
      *> function only when explicitly permitted in the function definition." A variable-length group per the
      *> 8.5.1.12.1 DEFINITION is one with a dynamic-length elementary item or dynamic-capacity table
      *> subordinate (an OCCURS DEPENDING group is a FIXED-length group and stays a legal argument - the
      *> first cut of this screen used the broader runtime-length predicate and the gate's pb61 leg caught
      *> it). Only LENGTH (15.50.4 r7) and BYTE-LENGTH (15.14.4 r6) define a variable-length-group value;
      *> UPPER-CASE does not (kb/Work PB124 wave 4, AR-15.3-14).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB124NG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 VLG.
          05 FIXED-PART PIC X(2).
          05 VD PIC X DYNAMIC LENGTH.
       01 RS PIC X(8).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION UPPER-CASE(VLG) TO RS
           STOP RUN.
*>--- test
*> id: pb124-vlg-type-argument
*> rules: [AR-15.3-14]
*> portable: unverified
*>---
      *> ISO 15.3: "If any function permits a type declaration as an argument, the type declaration shall
      *> not describe a variable-length group." TVLG's DYNAMIC LENGTH subordinate makes it one per the
      *> 8.5.1.12.1 definition (an OCCURS DEPENDING typedef is FIXED-length and stays legal - 15.50.4 r4a
      *> defines LENGTH over it, pinned by pb61). LENGTH(TVLG) answered a width silently before (kb/Work
      *> PB124 wave 4, AR-15.3-14).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB124NG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TVLG TYPEDEF.
          05 TA PIC X(3).
          05 TD PIC X DYNAMIC LENGTH.
       01 R PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION LENGTH(TVLG)
           STOP RUN.
*>--- test
*> id: pb62-all-subscript-mod
*> rules: [AR-15.3-14]
*> portable: unverified
*>---
      *> ISO 15.3: "When the definition of a function permits an argument to be repeated a variable number of
      *> times, a table may be referenced by specifying the data-name and any qualifiers that identify the table,
      *> followed immediately by subscripting where one or more of the subscripts is the word ALL." MOD's format (15.64.2) is `( argument-1 argument-2 )` - fixed at two, no repetition.
      *> Before PB62 the ALL was expanded at bind time for EVERY function, so this bound (and evaluated) over a
      *> one-occurrence table and was rejected over a three-occurrence one only by the arity count of the
      *> expansion - "takes N argument(s); M given" about arguments the user never wrote. Diagnosed as the
      *> inadmissible ALL it is, at ANY cardinality.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB62MODALL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC S9(4) OCCURS 1 TIMES VALUE 11.
       01 B PIC 9 VALUE 5.
       01 R PIC S9(4)V9(4).
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION MOD(E(ALL) B)
           STOP RUN.
*>--- test
*> id: pb6328_ec_argument_function_every_operand_position
*> rules: [AR-15.3-14]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
      *> §2023:15.3 AR14 (cite.py --check passed): "If the evaluation of an argument results in an incorrect value for that
      *> argument or for the returned value according to the rules specified in the function definition and no exception
      *> condition was raised during item identification or expression evaluation, the EC-ARGUMENT-FUNCTION exception
      *> condition is set to exist." The rule attaches to the FUNCTION REFERENCE: it names no statement kind and no
      *> condition kind, so one reference with one bad argument raises wherever the reference is written. The same
      *> sentence stands in §2002:15.2 and §2014:15.3, which is why this test is accepted from 2002, the edition that
      *> introduced both the condition and the >>TURN directive.
      *>
      *> The violating argument is the one the sibling test pb26_ec_argument_function_every_statement uses: FUNCTION
      *> CHAR(0) (§2023:15.15.3 AR2: "The value of argument-1 shall be greater than zero"). CHAR returns an alphanumeric item, which
      *> every position below accepts: a class condition's identifier-1 (§2023:8.8.4.4.3 SR8, NUMERIC: usage display)
      *> and a CANCEL target (§2023:14.9.5.3 SR1: "Identifier-1 shall be defined as an alphanumeric or national data item").
      *>
      *> WHAT FAILED (kb/Work PB6328, PB6223). Whether a statement is guarded for the condition was decided by a hand
      *> switch over condition kinds ending in `_ => false` (a relation was covered, a class condition, an
      *> alphabet-name class condition, a range's bounds and a window evaluated once per evaluation were not) and by a
      *> generated walk that did not enter the value tuple a CANCEL holds its dynamic name in. Each line below prints
      *> its position and then the declarative's CAUGHT; a position whose CAUGHT is missing is that defect returning.
      *> Every condition is evaluated at run time (W-Q is 0, so the OR's second operand runs; M is inside the reversed
      *> alphabet's range from Z), so a raise that fails to come is the guard missing and not a skipped evaluation.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. P6328OPSF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9.
       PROCEDURE DIVISION RETURNING R.
           MOVE 1 TO R
           GOBACK.
       END FUNCTION P6328OPSF.
       >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6328OPS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL IS "ZYXWVUTSRQPONMLKJIHGFEDCBA"
           ALPHABET A7 IS STANDARD-1
           CLASS DIGS IS "0" THRU "9".
       REPOSITORY.
           FUNCTION P6328OPSF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-Z PIC 9 VALUE 0.
       01 W-Q PIC 9 VALUE 0.
       01 W-X PIC X VALUE "M".
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
       H-P.
           DISPLAY "  CAUGHT".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           DISPLAY "1-RELATION".
           IF FUNCTION CHAR(W-Z) = "A" CONTINUE END-IF.
           DISPLAY "2-CLASS-NUMERIC".
           IF FUNCTION CHAR(W-Z) IS NUMERIC CONTINUE END-IF.
           DISPLAY "3-USER-CLASS".
           IF FUNCTION CHAR(W-Z) IS DIGS CONTINUE END-IF.
           DISPLAY "4-ALPHABET-CLASS".
           IF FUNCTION CHAR(W-Z) IS A7 CONTINUE END-IF.
           DISPLAY "5-RANGE-SUBJECT".
           EVALUATE FUNCTION CHAR(W-Z)
               WHEN "A" THRU "Z" IN AL CONTINUE
               WHEN OTHER CONTINUE
           END-EVALUATE.
           DISPLAY "6-RANGE-LOW-BOUND".
           EVALUATE W-X
               WHEN FUNCTION CHAR(W-Z) THRU "A" IN AL CONTINUE
               WHEN OTHER CONTINUE
           END-EVALUATE.
           DISPLAY "7-RANGE-HIGH-BOUND".
           EVALUATE W-X
               WHEN "Z" THRU FUNCTION CHAR(W-Z) IN AL CONTINUE
               WHEN OTHER CONTINUE
           END-EVALUATE.
           DISPLAY "8-WINDOW-RELATION".
           IF W-Q = 1 OR FUNCTION P6328OPSF = FUNCTION LOG10(W-Z)
               CONTINUE
           END-IF.
           DISPLAY "9-WINDOW-CLASS".
           IF W-Q = 1 OR (FUNCTION CHAR(W-Z) IS NUMERIC
               AND FUNCTION P6328OPSF = 1)
               CONTINUE
           END-IF.
           DISPLAY "10-CANCEL-TARGET".
           CANCEL FUNCTION CHAR(W-Z).
           DISPLAY "DONE".
           GOBACK.
END PROGRAM PB6328OPS.
*>--- test
*> id: pb6328_ec_argument_function_every_operand_position_below_2002
*> rules: [AR-15.3-14]
*> portable: unverified
*>---
      *> The edition gate under conformance:cases/15.3-Arguments/pb6328_ec_argument_function_every_operand_position.
      *> §2023:15.3 AR14's EC-ARGUMENT-FUNCTION is only OBSERVABLE where checking can be enabled, and the §2023:7.3
      *> compiler-directive facility - >>TURN (§2023:7.3.25) - is a COBOL-2002 introduction, so the same program (here
      *> its CANCEL position alone) is refused at 1985. The raise itself is edition-independent from 2002 on; this
      *> fixture exists so the 2002 floor of the checking half cannot drift unnoticed.
       >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6328OPSGATE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-Z PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           CANCEL FUNCTION CHAR(W-Z).
           STOP RUN.
*>--- test
*> id: pb6349_ec_argument_function_report_operands_below_2002
*> rules: [AR-15.3-14]
*> portable: unverified
*>---
      *> The edition gate under conformance:cases/15.3-Arguments/pb6349_ec_argument_function_report_operands.
      *> §2023:15.3 AR14's EC-ARGUMENT-FUNCTION is only OBSERVABLE where checking can be enabled, and the §2023:7.3
      *> compiler-directive facility - >>TURN (§2023:7.3.25) - is a COBOL-2002 introduction, so the same program (here
      *> one report with a SOURCE function alone) is refused at 1985. The raise itself is edition-independent from 2002
      *> on; this fixture exists so the 2002 floor of the checking half cannot drift unnoticed.
       >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6349ROGATE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT P1 ASSIGN TO "pb6349g.txt".
       DATA DIVISION.
       FILE SECTION.
       FD P1 REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01 W-Z PIC 9 VALUE 0.
       REPORT SECTION.
       RD R-1.
       01 DE-1 TYPE DE LINE PLUS 1.
          03 COLUMN 1 PIC 9 SOURCE FUNCTION LOG10 (W-Z).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT P1.
           INITIATE R-1.
           GENERATE DE-1.
           TERMINATE R-1.
           CLOSE P1.
           STOP RUN.
*>--- test
*> id: pb6349_ec_argument_function_report_operands
*> rules: [AR-15.3-14, GR-14.9.16.4-1, GR-14.9.46.4-3, GR-13.18.53.4-2, GR-13.18.54.4-3, GR-13.18.41.4-2, GR-13.18.12.4-3]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
      *> §2023:15.3 AR14 (cite.py --check passed): "If the evaluation of an argument results in an incorrect value for that
      *> argument or for the returned value according to the rules specified in the function definition and no exception
      *> condition was raised during item identification or expression evaluation, the EC-ARGUMENT-FUNCTION exception
      *> condition is set to exist." The rule attaches to the FUNCTION REFERENCE, wherever it is written, so a reference in
      *> a report group's operand raises when the GENERATE or TERMINATE that evaluates the operand runs. The same sentence
      *> stands in §2002:15.2 and §2014:15.3, which is why this test is accepted from 2002, the edition that introduced
      *> both the condition and the >>TURN directive.
      *>
      *> The violating argument is FUNCTION LOG10 (0): §2023:15.56.3 AR2 (cite.py --check passed): "The value of argument-1
      *> shall be greater than zero."
      *>
      *> WHERE EACH POSITION IS EVALUATED (each quotation passed cite.py --check):
      *>  - SOURCE: §2023:13.18.53.4 GR2, "Arithmetic-expression-1 specifies the operand of an implicit COMPUTE statement that
      *>    is executed implicitly whenever the associated item is printed." GENERATE prints the detail (§2023:14.9.16.4 GR1,
      *>    "Execution of a GENERATE data-name statement causes one instance of the specified detail to be printed"), so a
      *>    detail's SOURCE function runs inside the GENERATE; a control footing's runs inside the TERMINATE that prints it
      *>    (§2023:14.9.46.4 GR3b, "Each control footing is printed, if defined, beginning with the minor control footing").
      *>  - SUM: §2023:13.18.54.4 GR3, "The current content of each addend is implicitly added into the sum counter during
      *>    execution of GENERATE and TERMINATE statements"; GR7c2, adding takes place "whenever any GENERATE statement is
      *>    executed for a detail referenced by the UPON phrase", which names a detail of ANOTHER report in test 7
      *>    (§2023:13.18.54.3 SR7: "Data-name-2 shall be the name of a detail. It may be qualified only by a report-name.").
      *>  - PRESENT WHEN: §2023:13.18.41.4 GR2, "condition-1 of each PRESENT WHEN clause is evaluated before the processing of
      *>    any LINE clauses for the report group".
      *>  - CODE: §2023:13.18.12.4 GR3, "it is evaluated at the start of the processing for each body group".
      *>
      *> WHAT FAILED (kb/Work PB6349). The operands live in the report description, which the statement holds by reference
      *> and the walk that decides whether a statement is guarded for the condition did not enter, so every row below
      *> printed its label and no CAUGHT. A row whose CAUGHT is missing is that defect returning. Each GENERATE evaluates the
      *> operand once, so one CAUGHT follows its label. R-4's SUM is added at each GENERATE (test 4); its footing's SOURCE is
      *> evaluated when the footing is printed, at the TERMINATE (test 8), not at the chronologically first GENERATE, which
      *> prints no control footing (§2023:14.9.16.4 GR4). The reports TERMINATEd last print no footing and evaluate nothing.
       >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6349RO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT P1 ASSIGN TO "pb6349_1.txt".
           SELECT P2 ASSIGN TO "pb6349_2.txt".
           SELECT P3 ASSIGN TO "pb6349_3.txt".
           SELECT P4 ASSIGN TO "pb6349_4.txt".
           SELECT P5 ASSIGN TO "pb6349_5.txt".
           SELECT P6 ASSIGN TO "pb6349_6.txt".
           SELECT P7 ASSIGN TO "pb6349_7.txt".
           SELECT P8 ASSIGN TO "pb6349_8.txt".
       DATA DIVISION.
       FILE SECTION.
       FD P1 REPORT IS R-1.
       FD P2 REPORT IS R-2.
       FD P3 REPORT IS R-3.
       FD P4 REPORT IS R-4.
       FD P5 REPORT IS R-5.
       FD P6 REPORT IS R-6.
       FD P7 REPORT IS R-7.
       FD P8 REPORT IS R-8.
       WORKING-STORAGE SECTION.
       01 W-Z PIC 9 VALUE 0.
       01 W-ONE PIC 9 VALUE 1.
       01 W-TAB VALUE "ABC".
          05 W-T PIC X OCCURS 3.
       01 W-CC VALUE "AB".
          05 W-C PIC X OCCURS 2.
       REPORT SECTION.
       RD R-1.
       01 DE-1 TYPE DE LINE PLUS 1.
          03 COLUMN 1 PIC 9 SOURCE FUNCTION LOG10 (W-Z).
       RD R-2.
       01 DE-2 TYPE DE LINE PLUS 1.
          03 COLUMN 1 PIC 9 SOURCE FUNCTION LOG10 (W-Z) + 1.
       RD R-3.
       01 DE-3 TYPE DE LINE PLUS 1.
          03 COLUMN 1 PIC X SOURCE W-T (FUNCTION LOG10 (W-Z) + 1).
       RD R-4 CONTROL FINAL.
       01 DE-4 TYPE DE LINE PLUS 1.
          03 COLUMN 1 PIC 9 SOURCE W-ONE.
       01 TYPE CF FINAL LINE PLUS 1.
          03 COLUMN 1 PIC 9 SUM FUNCTION LOG10 (W-Z).
          03 COLUMN 3 PIC 9 SOURCE FUNCTION LOG10 (W-Z).
       RD R-5.
       01 DE-5 TYPE DE LINE PLUS 1.
          03 COLUMN 1 PIC 9 SOURCE W-ONE PRESENT WHEN FUNCTION LOG10 (W-Z) < 5.
       RD R-6 CODE W-C (FUNCTION LOG10 (W-Z) + 1).
       01 DE-6 TYPE DE LINE PLUS 1.
          03 COLUMN 1 PIC 9 SOURCE W-ONE.
       RD R-7.
       01 DE-7 TYPE DE LINE PLUS 1.
          03 COLUMN 1 PIC 9 SOURCE W-ONE.
       RD R-8 CONTROL FINAL.
       01 DE-8 TYPE DE LINE PLUS 1.
          03 COLUMN 1 PIC 9 SOURCE W-ONE.
       01 TYPE CF FINAL LINE PLUS 1.
          03 COLUMN 1 PIC 9 SUM FUNCTION LOG10 (W-Z) UPON DE-7 OF R-7.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
       H-P.
           DISPLAY "  CAUGHT".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT P1 P2 P3 P4 P5 P6 P7 P8.
           INITIATE R-1 R-2 R-3 R-4 R-5 R-6 R-7 R-8.
           DISPLAY "1-SOURCE-FUNCTION".
           GENERATE DE-1.
           DISPLAY "2-SOURCE-EXPRESSION".
           GENERATE DE-2.
           DISPLAY "3-SOURCE-SUBSCRIPT".
           GENERATE DE-3.
           DISPLAY "4-SUM".
           GENERATE DE-4.
           DISPLAY "5-PRESENT-WHEN".
           GENERATE DE-5.
           DISPLAY "6-CODE-SUBSCRIPT".
           GENERATE DE-6.
           DISPLAY "7-SUM-UPON-OTHER-REPORT".
           GENERATE DE-7.
           DISPLAY "8-TERMINATE-SOURCE".
           TERMINATE R-4.
           TERMINATE R-1 R-2 R-3 R-5 R-6 R-7 R-8.
           CLOSE P1 P2 P3 P4 P5 P6 P7 P8.
           DISPLAY "DONE".
           GOBACK.
END PROGRAM PB6349RO.
*>--- test
*> id: pb58-max-strong
*> rules: [AR-15.3-2]
*> portable: unverified
*>---
      *> PB58 - the argument-screen predicate the class column could not carry. ISO 15.59.3 r1: "nor shall it be a strongly-typed group item".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGMAXSTRONG.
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
       PROCEDURE DIVISION.
           MOVE FUNCTION MAX(SG "AB") TO A20.
           STOP RUN.
*>--- test
*> id: pb58_argument_predicates_legal
*> rules: [AR-15.3-2, AR-15.3-6, AR-15.9.3-3, AR-15.18.3-1, AR-15.18.3-2, AR-15.18.3-3, AR-15.22.3-1, AR-15.23.3-1, AR-15.23.3-2, AR-15.24.3-1, AR-15.37.3-2, AR-15.37.3-3, AR-15.48.3-3, AR-15.57.3-1, AR-15.59.3-2, RV-15.59.4-3, AR-15.64.3-1, AR-15.67.3-1, AR-15.69.3-1, AR-15.70.3-1, AR-15.71.3-1, AR-15.71.3-3, AR-15.72.3-1, AR-15.72.3-3, AR-15.78.3-1, AR-15.79.3-1, AR-15.87.3-3, RV-15.87.4-1, RV-15.88.4-1, AR-15.93.3-1, AR-15.97.3-1, AR-15.88.3-1]
*> accept: [2023]
*> portable: unverified
*>---
      *> PB58 - the argument screen's new predicate kinds must never OVER-reject: every shape below is legal
      *> under its function's 15.x.3 argument rule and compiles and runs. ORD of a one-character item and a
      *> one-character reference-modified view (15.70.3 r1); LOWER-CASE/REVERSE of non-empty operands
      *> (15.57.3/15.78.3 r1); TRIM with a single-character argument-2 (15.96.3 r2); FIND-STRING with an
      *> integer DATA ITEM and an integer LITERAL as argument-3 (15.37.3 r3); MAX over an ordinary (not
      *> strongly-typed) group (15.59.3 r1); ORD-MAX/ORD-MIN over same-class lists (15.71.3/15.72.3 r3);
      *> ANNUITY with an integer argument-2 (15.9.3 r3); MOD with integer literals; the date family with
      *> integer arguments (15.22.3/15.24.3/15.23.3); NUMVAL/NUMVAL-F/TEST-NUMVAL over string literals
      *> (15.67.3/15.69.3/15.93.3 r1); SUM over a numeric list (15.88.3 r1); CONCAT over display items, an
      *> unsigned integer numeric item and an unsigned integer literal (15.18.3 r1/r2/r3) and over an
      *> all-national list; INTEGER-OF-FORMATTED-DATE with a data-item argument-2 of the format's class
      *> (15.48.3 r3); SECONDS-FROM-FORMATTED-TIME with ALL "hh:mm:ss" as the format literal (8.3.3.6.3 SR1
      *> - a figurative constant is admitted where 'literal' appears; it was COBOL1517); SUBSTITUTE
      *> with an EMPTY argument-3 (a deletion - only argument-1/-2 carry 15.87.3 r3's zero-length rule).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB58PREDLEGAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X3    PIC X(3) VALUE "ABC".
       01 X1    PIC X VALUE "B".
       01 N9    PIC 9(3) VALUE 5.
       01 I2    PIC 9(2) VALUE 2.
       01 NAT   PIC N(3) VALUE N"ABC".
       01 R     PIC S9(9)V99.
       01 E     PIC -(9)9.99.
       01 T     PIC 9(4).
       01 A20   PIC X(20).
       01 NA20  PIC N(20).
       01 D8    PIC X(8) VALUE "20240102".
       01 TM8   PIC X(8) VALUE "01:02:03".
       01 GRP.
          05 G1 PIC X(2) VALUE "AB".
          05 G2 PIC X(2) VALUE "CD".
       PROCEDURE DIVISION.
           COMPUTE T = FUNCTION ORD(X1).
           DISPLAY "ORD=" T.
           COMPUTE T = FUNCTION ORD(X3(2:1)).
           DISPLAY "ORDRM=" T.
           MOVE FUNCTION LOWER-CASE(X3(1:1)) TO A20.
           DISPLAY "LOW=" A20.
           MOVE FUNCTION REVERSE(X3) TO A20.
           DISPLAY "REV=" A20.
           MOVE FUNCTION TRIM(X3 "C") TO A20.
           DISPLAY "TRIM=" A20.
           COMPUTE T = FUNCTION FIND-STRING(X3 "B" I2).
           DISPLAY "FIND=" T.
           COMPUTE T = FUNCTION FIND-STRING(X3 "C" 0).
           DISPLAY "FIND0=" T.
           MOVE FUNCTION MAX(GRP "AAAA") TO A20.
           DISPLAY "MAXG=" A20.
           COMPUTE T = FUNCTION ORD-MAX(X3 "ZZ" X1).
           DISPLAY "ORDMAX=" T.
           COMPUTE T = FUNCTION ORD-MIN(N9 I2 7).
           DISPLAY "ORDMIN=" T.
           COMPUTE R = FUNCTION ANNUITY(0 I2).
           MOVE R TO E.
           DISPLAY "ANN=" E.
           COMPUTE R = FUNCTION MOD(7 2).
           MOVE R TO E.
           DISPLAY "MOD=" E.
           COMPUTE T = FUNCTION DATE-OF-INTEGER(N9).
           DISPLAY "DOI=" T.
           COMPUTE T = FUNCTION DAY-OF-INTEGER(N9).
           DISPLAY "DAYOI=" T.
           COMPUTE T = FUNCTION DATE-TO-YYYYMMDD(240102 I2 2000).
           DISPLAY "DTY=" T.
           COMPUTE R = FUNCTION NUMVAL(" 12.5 ").
           MOVE R TO E.
           DISPLAY "NV=" E.
           COMPUTE R = FUNCTION NUMVAL-F(" 1.5E+1 ").
           MOVE R TO E.
           DISPLAY "NVF=" E.
           COMPUTE T = FUNCTION TEST-NUMVAL("12.5").
           DISPLAY "TNV=" T.
           COMPUTE R = FUNCTION SUM(N9 I2 3.5).
           MOVE R TO E.
           DISPLAY "SUM=" E.
           MOVE FUNCTION CONCAT("A" N9 "-" 12 X3) TO A20.
           DISPLAY "CAT=[" A20 "]".
           MOVE FUNCTION CONCAT(NAT N"X") TO NA20.
           DISPLAY "CATN=[" FUNCTION DISPLAY-OF(NA20) "]".
           COMPUTE T = FUNCTION INTEGER-OF-FORMATTED-DATE("YYYYMMDD" D8).
           DISPLAY "IOFD=" T.
           COMPUTE R = FUNCTION SECONDS-FROM-FORMATTED-TIME(ALL "hh:mm:ss" TM8).
           MOVE R TO E.
           DISPLAY "SFFTALL=" E.
           MOVE FUNCTION SUBSTITUTE(X3 "A" "" "C" "ZZ") TO A20.
           DISPLAY "SUBST=[" A20 "]".
           GOBACK.
       END PROGRAM PB58PREDLEGAL.
*>--- test
*> id: pb1-string-arg-numeric
*> rules: [AR-15.3-2, AR-15.78.3-1]
*> portable: unverified
*>---
*> ISO 15.78.3 rule 1 - "Argument-1 shall be of class alphabetic, alphanumeric, or national". FUNCTION
*> REVERSE over a NUMERIC item was accepted and reversed the digit characters, so REVERSE(1234) gave
*> "4321". The mirror of the ABS case: one dead table (ArgKinds "s"), both directions unscreened (PB1).
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGPB1STRARGNUM.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N PIC 9(4) VALUE 1234.
01 S PIC X(10).
PROCEDURE DIVISION.
MAIN.
    MOVE FUNCTION REVERSE(N) TO S.
    STOP RUN.
*>--- test
*> id: pb124_boolean_argument_boundary
*> rules: [AR-15.3-3]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB124 (AR-15.3-3 b) — the boolean-expression ARGUMENT predicate's space-separated boundary.
      *> ISO 8.4.3.2.3 SR8 admits a boolean expression as a function argument; the scan that recognizes one
      *> used to run to the argument LIST's end, so on a multi-argument call a B-operator ANYWHERE later
      *> predicated EVERY earlier argument into the boolean alternative — CONCAT(WS-A B1 B-AND B0) routed the
      *> alphanumeric WS-A down the boolean channel. A boolean expression connects every term with an operator
      *> (8.8.2 r1), so two ADJACENT operand terms are an argument boundary. Hand-derived: B"1" B-AND B"0" =
      *> B"0" -> INTEGER-OF-BOOLEAN = 0; the subscripted pair BT(1) B-AND BT(2) = B"1" -> INTEGER-OF-BOOLEAN = 1.
      *> CONCAT's argument is a "data item or literal" (15.18.3 AR1), so a boolean expression is no CONCAT argument
      *> (kb/Work PB4711, pb4711-concat-boolean-expression refuses it); the boundary stays witnessed for CONCAT by
      *> adjacent boolean items and literals: CONCAT(WS-A B1 B0) = "ab10", CONCAT("x" B1 B"1") = "x11".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB124BB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC XX VALUE "ab".
       01 B1 PIC 1 VALUE B"1".
       01 B0 PIC 1 VALUE B"0".
       01 BT-TAB.
          05 BT PIC 1 OCCURS 2 TIMES VALUE B"1".
       01 R PIC 9(4).
       01 RS PIC X(6).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION INTEGER-OF-BOOLEAN(B1 B-AND B1)
           IF R = 1 DISPLAY "IOB OK" ELSE DISPLAY "IOB BAD " R END-IF
           COMPUTE R = FUNCTION INTEGER-OF-BOOLEAN(BT(1) B-AND BT(2))
           IF R = 1 DISPLAY "SUB OK" ELSE DISPLAY "SUB BAD " R END-IF
           MOVE FUNCTION CONCAT(WS-A B1 B0) TO RS
           IF RS = "ab10  " DISPLAY "CAT OK" ELSE DISPLAY "CAT BAD [" RS "]"
           END-IF
           MOVE FUNCTION CONCAT("x" B1 B"1") TO RS
           IF RS = "x11   " DISPLAY "LIT OK" ELSE DISPLAY "LIT BAD [" RS "]"
           END-IF
           GOBACK.
END PROGRAM PB124BB.
