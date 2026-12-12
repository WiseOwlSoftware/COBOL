      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb1034-abbreviated-not-gteq
      *> rules: [FMT-8.7.5.1]
      *> portable: unverified
      *>---
      *> kb/Work PB1034, the abbreviated-combined-relation consumer of the one operator rule. ISO 1989:2023
      *> 8.8.4.12.2 prints the abbreviated tail's operator as `{ NOT | simple-relational-operator |
      *> extended-relational-operator }`, and 8.7.5.1 prints those two operator sets: neither has `>=` with a NOT,
      *> and the NOTE to 8.8.4.12.4 GR1 says "NOT cannot immediately precede an extended-relational operator".
      *> Before the operator rule was narrowed this compiled and expanded as A NOT >= C at every edition.
      *> kb/Work PB5123: at 85 the NOT is the LOGICAL operator (§1985:VI.6.3.3 GRL2.2), so the program is the
      *> 1985 form (A > B) AND (NOT (A >= C)) — cases/VI.6.3@1985-CONDITIONAL-EXPRESSIONS/
      *> pb5123_logical_not_before_relop runs it — which ISO 2002 prohibited (§2002:F.1 item 22): from 2002 it is
      *> refused by name, COBOL0902 (construct abbreviated-not-logical-removed-2002), not as a parse error.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1034NEG6.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 5.
       01 B PIC 9 VALUE 3.
       01 C PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       MAIN.
           IF A > B AND NOT >= C
               DISPLAY "X"
           ELSE
               DISPLAY "Y"
           END-IF
           STOP RUN.
      *>--- test
      *> id: l1c26_relational_operator_spellings
      *> rules: [SR-8.7.5.2-1, SR-8.7.5.2-3, SR-8.7.5.2-5, SR-8.7.5.2-7, SR-8.7.5.2-8, SR-8.7.5.2-10]
      *> accept: [85, 2002]
      *>---
      *> ISO §2023:8.7.5.2 SR1 SR3 SR5 SR7 SR8 SR10 — relop spellings agree
      *> SR1:  "Format 1 specifies simple relational operators."
      *> SR3:  "> is an abbreviation for GREATER THAN."
      *> SR5:  "< is an abbreviation for LESS THAN."
      *> SR7:  "= is an abbreviation for EQUAL TO."
      *> SR8:  "NOT = is an abbreviation for NOT EQUAL."
      *> SR10: "<= is an abbreviation for LESS THAN OR EQUAL TO."
      *> cite.py --check:
      *>   OK  §2023:8.7.5.2 SR1  (Syntax rules)
      *>   OK  §2023:8.7.5.2 SR3  (Syntax rules)
      *>   OK  §2023:8.7.5.2 SR5  (Syntax rules)
      *>   OK  §2023:8.7.5.2 SR7  (Syntax rules)
      *>   OK  §2023:8.7.5.2 SR8  (Syntax rules)
      *>   OK  §2023:8.7.5.2 SR10  (Syntax rules)
      *>   OK  §2023:8.8.4.12.4 GR1  (General rule)  abbreviated combined
      *>       relation: "the last stated relational operator were
      *>       inserted in place of the omitted relational operator"
      *> §2023:8.7.5.1 (general format): every operator is "IS <op>" with IS
      *> optional (not underlined) and THAN / TO optional; GREATER,
      *> LESS, EQUAL, NOT, OR are the required words. §2023:8.8.4.12.2 lets a
      *> simple-relational-operator follow AND / OR with the subject
      *> omitted (SR1 is what makes Format 1 eligible there).
      *> A = 5 is compared with X = 3, 5, 7 in turn; each line shows the
      *> truth value (T/F) at X = 3, 5, 7. An abbreviation means exactly
      *> the full form, so each symbol line equals its word line:
      *>   > / GREATER THAN      : 5>3 T, 5>5 F, 5>7 F           -> TFF
      *>   < / LESS THAN         : 5<3 F, 5<5 F, 5<7 T           -> FFT
      *>   = / EQUAL TO          : F, T, F                       -> FTF
      *>   NOT = / NOT EQUAL     : negation of EQUAL             -> TFT
      *>   <= / LESS THAN OR EQUAL TO : 5<=3 F, 5<=5 T, 5<=7 T   -> FTT
      *> SR1 (Format 1 spellings in the abbreviated position):
      *>   A > X AND < 9  = (A > X) AND (A < 9)                  -> TFF
      *>   A = X OR > X   = (A = X) OR (A > X)                   -> TTF
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C26C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A                       PIC 9 VALUE 5.
       01  X                       PIC 9.
       01  I                       PIC 9.
       01  RT.
           05  RROW OCCURS 22.
               10  RC              PIC X OCCURS 3.
       PROCEDURE DIVISION.
       M-1.
           PERFORM EVAL-ALL VARYING I FROM 1 BY 1 UNTIL I > 3
           DISPLAY "GT >                       " RROW(1)
           DISPLAY "GT IS >                    " RROW(2)
           DISPLAY "GT GREATER THAN            " RROW(3)
           DISPLAY "GT IS GREATER              " RROW(4)
           DISPLAY "LT <                       " RROW(5)
           DISPLAY "LT IS <                    " RROW(6)
           DISPLAY "LT LESS THAN               " RROW(7)
           DISPLAY "LT IS LESS                 " RROW(8)
           DISPLAY "EQ =                       " RROW(9)
           DISPLAY "EQ IS =                    " RROW(10)
           DISPLAY "EQ EQUAL TO                " RROW(11)
           DISPLAY "EQ IS EQUAL                " RROW(12)
           DISPLAY "NE NOT =                   " RROW(13)
           DISPLAY "NE IS NOT =                " RROW(14)
           DISPLAY "NE NOT EQUAL               " RROW(15)
           DISPLAY "NE IS NOT EQUAL TO         " RROW(16)
           DISPLAY "LE <=                      " RROW(17)
           DISPLAY "LE IS <=                   " RROW(18)
           DISPLAY "LE LESS THAN OR EQUAL TO   " RROW(19)
           DISPLAY "LE IS LESS OR EQUAL        " RROW(20)
           DISPLAY "AB > X AND < 9             " RROW(21)
           DISPLAY "AB = X OR > X              " RROW(22)
           EXIT PROGRAM.
       EVAL-ALL.
           COMPUTE X = 2 * I + 1
           IF A > X MOVE "T" TO RC(1, I)
               ELSE MOVE "F" TO RC(1, I) END-IF
           IF A IS > X MOVE "T" TO RC(2, I)
               ELSE MOVE "F" TO RC(2, I) END-IF
           IF A GREATER THAN X MOVE "T" TO RC(3, I)
               ELSE MOVE "F" TO RC(3, I) END-IF
           IF A IS GREATER X MOVE "T" TO RC(4, I)
               ELSE MOVE "F" TO RC(4, I) END-IF
           IF A < X MOVE "T" TO RC(5, I)
               ELSE MOVE "F" TO RC(5, I) END-IF
           IF A IS < X MOVE "T" TO RC(6, I)
               ELSE MOVE "F" TO RC(6, I) END-IF
           IF A LESS THAN X MOVE "T" TO RC(7, I)
               ELSE MOVE "F" TO RC(7, I) END-IF
           IF A IS LESS X MOVE "T" TO RC(8, I)
               ELSE MOVE "F" TO RC(8, I) END-IF
           IF A = X MOVE "T" TO RC(9, I)
               ELSE MOVE "F" TO RC(9, I) END-IF
           IF A IS = X MOVE "T" TO RC(10, I)
               ELSE MOVE "F" TO RC(10, I) END-IF
           IF A EQUAL TO X MOVE "T" TO RC(11, I)
               ELSE MOVE "F" TO RC(11, I) END-IF
           IF A IS EQUAL X MOVE "T" TO RC(12, I)
               ELSE MOVE "F" TO RC(12, I) END-IF
           IF A NOT = X MOVE "T" TO RC(13, I)
               ELSE MOVE "F" TO RC(13, I) END-IF
           IF A IS NOT = X MOVE "T" TO RC(14, I)
               ELSE MOVE "F" TO RC(14, I) END-IF
           IF A NOT EQUAL X MOVE "T" TO RC(15, I)
               ELSE MOVE "F" TO RC(15, I) END-IF
           IF A IS NOT EQUAL TO X MOVE "T" TO RC(16, I)
               ELSE MOVE "F" TO RC(16, I) END-IF
           IF A <= X MOVE "T" TO RC(17, I)
               ELSE MOVE "F" TO RC(17, I) END-IF
           IF A IS <= X MOVE "T" TO RC(18, I)
               ELSE MOVE "F" TO RC(18, I) END-IF
           IF A LESS THAN OR EQUAL TO X MOVE "T" TO RC(19, I)
               ELSE MOVE "F" TO RC(19, I) END-IF
           IF A IS LESS OR EQUAL X MOVE "T" TO RC(20, I)
               ELSE MOVE "F" TO RC(20, I) END-IF
           IF A > X AND < 9 MOVE "T" TO RC(21, I)
               ELSE MOVE "F" TO RC(21, I) END-IF
           IF A = X OR > X MOVE "T" TO RC(22, I)
               ELSE MOVE "F" TO RC(22, I) END-IF.
       END PROGRAM L1C26C.
      *>--- test
      *> id: pb1034_printed_relational_operator_set
      *> rules: [SR-8.7.5.2-2, FMT-8.7.5.1, FMT-8.8.4.2.2, 1985-GR-VI.6.3.1.1-T1.1, 1985-GR-VI.6.3.1.1-T1.2, 1985-GR-VI.6.3.1.1-T1.3, 1985-GR-VI.6.3.1.1-T1.4, 1985-GR-VI.6.3.1.1-T1.5]
      *> accept: [85]
      *>---
      *> kb/Work PB1034. ISO 1989:2023 8.8.4.2.2 Format 1 (General-relation), read off the RENDERED page (PDF p217,
      *> printed 187): IS [NOT] GREATER THAN, IS [NOT] >, IS [NOT] LESS THAN, IS [NOT] <, IS [NOT] EQUAL TO,
      *> IS [NOT] =, IS <>, IS GREATER THAN OR EQUAL TO, IS >=, IS LESS THAN OR EQUAL TO, IS <=. IS is not underlined
      *> and THAN / TO are not underlined, so each is optional (5.2.3). This is the positive half: every printed
      *> spelling EXCEPT the symbol <> compiles at every edition and evaluates by the rule 8.8.4.2.4 gives numeric
      *> operands. `<>` is a COBOL-2014 introduction (VCR row 7.26, kb/Work PB1459, PB3604: COBOL0900 below 2014), so
      *> its printed `IS <>` spelling is asserted in 2014/pb1034_is_not_equal_symbol. The five
      *> spellings it does NOT print (NOT >=, NOT <=, NOT GREATER THAN OR EQUAL TO, NOT LESS THAN OR EQUAL TO, and
      *> EQUAL THAN) are the pb1034-* negatives.
      *>   cite.py --check 8.8.4.2.4 "For operands whose class is numeric, a comparison is made with respect to the
      *>     algebraic value of the operands" -> OK
      *> A = 5, B = 3, C = 5. A against B: greater, so GREATER THAN / > / NOT LESS THAN / NOT < / NOT = /
      *> GREATER THAN OR EQUAL TO / >= are true; their complements false. A against C: equal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1034POS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 5.
       01 B PIC 9 VALUE 3.
       01 C PIC 9 VALUE 5.
       PROCEDURE DIVISION.
       MAIN.
           IF A IS GREATER THAN B DISPLAY "01T" ELSE DISPLAY "01F".
           IF A IS NOT GREATER THAN B DISPLAY "02T" ELSE DISPLAY "02F".
           IF A > B DISPLAY "03T" ELSE DISPLAY "03F".
           IF A NOT > B DISPLAY "04T" ELSE DISPLAY "04F".
           IF A IS LESS THAN B DISPLAY "05T" ELSE DISPLAY "05F".
           IF A IS NOT LESS THAN B DISPLAY "06T" ELSE DISPLAY "06F".
           IF A < B DISPLAY "07T" ELSE DISPLAY "07F".
           IF A NOT < B DISPLAY "08T" ELSE DISPLAY "08F".
           IF A IS EQUAL TO B DISPLAY "09T" ELSE DISPLAY "09F".
           IF A IS NOT EQUAL TO B DISPLAY "10T" ELSE DISPLAY "10F".
           IF A = B DISPLAY "11T" ELSE DISPLAY "11F".
           IF A NOT = B DISPLAY "12T" ELSE DISPLAY "12F".
           IF A IS GREATER THAN OR EQUAL TO B DISPLAY "13T"
              ELSE DISPLAY "13F".
           IF A IS >= B DISPLAY "14T" ELSE DISPLAY "14F".
           IF A IS LESS THAN OR EQUAL TO B DISPLAY "15T"
              ELSE DISPLAY "15F".
           IF A IS <= B DISPLAY "16T" ELSE DISPLAY "16F".
           IF A GREATER OR EQUAL C DISPLAY "17T" ELSE DISPLAY "17F".
           IF A LESS OR EQUAL C DISPLAY "18T" ELSE DISPLAY "18F".
           IF A >= C DISPLAY "19T" ELSE DISPLAY "19F".
           IF A <= C DISPLAY "20T" ELSE DISPLAY "20F".
           IF A GREATER C DISPLAY "21T" ELSE DISPLAY "21F".
           IF A IS EQUAL C DISPLAY "22T" ELSE DISPLAY "22F".
           EXIT PROGRAM.
       END PROGRAM PB1034POS.
      *>--- test
      *> id: l1_perform_until_condition_forms
      *> rules: [SR-8.7.5.2-2, SR-8.7.5.2-4, SR-14.9.28.3-7, FMT-8.8.4.5.2, FMT-8.8.4.10.2]
      *> accept: [2002, 2023]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.28.3 SR7 — "Condition-1, condition-2, … , may be any
      *> conditional expression. (See 8.8.4, Conditional expressions.)"
      *>
      *> This is a PERMISSIVE rule: it does not restrict the UNTIL
      *> slot, it opens it to the WHOLE of §2023:8.8.4. A rule of that shape
      *> is discharged by showing the position is not narrowed, so each
      *> leg below writes a DIFFERENT §2023:8.8.4 form into an UNTIL slot
      *> and prints a value derived from that form's own rules. A slot
      *> narrowed to, say, a simple relation condition would fail to
      *> compile these; a slot that accepted them but evaluated them
      *> wrongly would print a different number. Both failure modes are
      *> visible, which is why every leg prints a COUNT or a settled
      *> operand value rather than an OK/BAD verdict.
      *>
      *> The last leg exercises condition-2, which SR7 names alongside
      *> condition-1, in the AFTER phrase of a varying-phrase.
      *>
      *> The rule is worded identically in COBOL-85/2002/2014/2023.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1PFCF07.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A       PIC 9     VALUE 0.
       01 B       PIC 9     VALUE 0.
       01 A2      PIC 9     VALUE 0.
       01 A3      PIC 9     VALUE 0.
       01 ST      PIC 9     VALUE 0.
          88 ST-DONE        VALUE 1.
       01 C-CN    PIC 9     VALUE 0.
       01 SNEG    PIC S9(3) VALUE -3.
       01 SPOS    PIC S9(3) VALUE -3.
       01 C-SGN1  PIC 9     VALUE 0.
       01 C-SGN2  PIC 9     VALUE 0.
       01 CX      PIC X(3)  VALUE "123".
       01 C-CLS   PIC 9     VALUE 0.
       01 EA      PIC 9     VALUE 0.
       01 EB      PIC 9     VALUE 5.
       01 NA      PIC 9     VALUE 0.
       01 VI      PIC 9     VALUE 0.
       01 VJ      PIC 9     VALUE 0.
       01 C-AF    PIC 99    VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
      *> (a) §2023:8.8.4.11 complex combined condition with parentheses.
      *> B stays 0, so (A > 2 AND B = 0) OR A > 5 first holds when
      *> A reaches 3 — the loop stops there and A prints 3.
           PERFORM UNTIL (A > 2 AND B = 0) OR A > 5
               ADD 1 TO A
           END-PERFORM.
           DISPLAY "SR7-COMPLEX=" A.
      *> (b) §2023:8.8.4.12 abbreviated combined relation condition.
      *> §2023:8.8.4.12.4 GR1: "the last preceding stated subject were
      *> inserted in place of the omitted subject", so A2 = 1 OR 2 OR 3
      *> is (A2 = 1) OR (A2 = 2) OR (A2 = 3). False at 0, true at 1.
           PERFORM UNTIL A2 = 1 OR 2 OR 3
               ADD 1 TO A2
           END-PERFORM.
           DISPLAY "SR7-ABBREV=" A2.
      *> (c) the same abbreviation carrying NOT — the form §2023:8.8.4.12.4's
      *> own NOTE table expands as "a > b AND NOT < c" ->
      *> "((a > b) AND (a NOT < c))". So A3 NOT < 2 AND NOT > 9 is
      *> (A3 NOT < 2) AND (A3 NOT > 9): false at 0 and 1 (both ARE
      *> less than 2), true at 2 — which is neither less than 2 nor
      *> greater than 9. A3 prints 2.
           PERFORM UNTIL A3 NOT < 2 AND NOT > 9
               ADD 1 TO A3
           END-PERFORM.
           DISPLAY "SR7-ABBNOT=" A3.
      *> (d) §2023:8.8.4.5 simple condition-name condition. ST-DONE is true
      *> when ST holds 1, so exactly one pass.
           PERFORM UNTIL ST-DONE
               ADD 1 TO C-CN
               ADD 1 TO ST
           END-PERFORM.
           DISPLAY "SR7-CONDNM=" C-CN.
      *> (e) §2023:8.8.4.7 simple sign condition, TRUE at entry. §2023:8.8.4.7.4
      *> GR1 b): NEGATIVE "is true if the value is less than zero", and
      *> SNEG holds -3, so §2023:14.9.28.4 GR10 passes control straight to
      *> the end of the PERFORM — zero passes.
           PERFORM UNTIL SNEG IS NEGATIVE
               ADD 1 TO C-SGN1
           END-PERFORM.
           DISPLAY "SR7-SIGN-T=" C-SGN1.
      *> (f) the same sign condition under NOT, FALSE at entry: -3, -2
      *> and -1 are each less than zero, 0 is not, so three passes.
           PERFORM UNTIL SPOS IS NOT NEGATIVE
               ADD 1 TO C-SGN2
               ADD 1 TO SPOS
           END-PERFORM.
           DISPLAY "SR7-SIGN-F=" C-SGN2.
      *> (g) §2023:8.8.4.4 class condition inside a §2023:8.8.4.10 complex
      *> negated condition. §2023:8.8.4.4.4 GR3n 2.: for an item whose
      *> category is NOT numeric the NUMERIC test "is true if the
      *> content … consists entirely of the characters 0, 1, 2, 3, …,
      *> 9". "123" does, "12A" does not, so exactly one pass.
           PERFORM UNTIL NOT (CX IS NUMERIC)
               ADD 1 TO C-CLS
               MOVE "12A" TO CX
           END-PERFORM.
           DISPLAY "SR7-CLASS =" C-CLS.
      *> (h) §2023:8.8.4.2 relation condition with an ARITHMETIC EXPRESSION
      *> on both sides. EB is 5, so EA + 1 > EB - 1 is EA + 1 > 4,
      *> first true when EA reaches 4.
           PERFORM UNTIL EA + 1 > EB - 1
               ADD 1 TO EA
           END-PERFORM.
           DISPLAY "SR7-ARITH =" EA.
      *> (i) nested parentheses (§2023:8.8.4.11.3). ((NA > 1) AND ((NA = 2)
      *> OR (NA = 4))) first holds at 2.
           PERFORM UNTIL ((NA > 1) AND ((NA = 2) OR (NA = 4)))
               ADD 1 TO NA
           END-PERFORM.
           DISPLAY "SR7-NESTED=" NA.
      *> (j) CONDITION-2 — SR7 names it, so the AFTER slot is measured
      *> too, with an abbreviated combined relation in it. VJ = 2 OR 3
      *> is (VJ = 2) OR (VJ = 3), so the inner level admits VJ = 1
      *> only; §2023:14.9.28.4 GR13e runs the body once per outer value
      *> and the outer level admits VI = 1 and 2. Two body executions.
           PERFORM VARYING VI FROM 1 BY 1 UNTIL VI > 2
                   AFTER VJ FROM 1 BY 1 UNTIL VJ = 2 OR 3
               ADD 1 TO C-AF
           END-PERFORM.
           DISPLAY "SR7-COND-2=" C-AF.
           GOBACK.
       END PROGRAM L1PFCF07.
      *>--- test
      *> id: pb333_start_general_relation_operators
      *> rules: [SR-8.7.5.2-6, SR-8.7.5.2-9, SR-14.9.41.3-3, FMT-14.9.41.2, 1985-GR-VIII.4.7.4-9, 1985-GR-IX.4.7.4-9]
      *> accept: [85]
      *>---
      *> START KEY OPERATORS ARE THE GENERAL-RELATION SET (kb/Work PB333).
      *> ISO 14.9.41.3 SR3: relational-operator "is a relational
      *> operator specified in the general-relation format of 8.8.4.2,
      *> Simple relation conditions, with the exception of the relational
      *> operators 'IS NOT EQUAL TO' or 'IS NOT='". 8.8.4.2.2 Format 1
      *> brackets [NOT] on GREATER THAN, >, LESS THAN, <, EQUAL TO and =
      *> only. The operator rule that rejects NOT >= and its spellings must
      *> still ACCEPT every alternative below; each positions exactly as
      *> 14.9.41.4 GR17 e) 1. says (the first record whose key satisfies
      *> the comparison), and READ NEXT then delivers that record.
      *> DERIVATION - the file holds AB01, AB02, CD03.
      *>  . NOT LESS THAN AB02 / NOT < AB02: first key >= AB02 -> AB02.
      *>  . GREATER THAN AB01: first key > AB01 -> AB02.
      *>  . GREATER THAN OR EQUAL TO AB05 / >= AB05: first key >= AB05
      *>    -> CD03.
      *>  . EQUAL TO CD03 -> CD03.
      *>  . 9.1.13.2 rule 1: '00' for every successful START and READ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB333GRO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "pb333gro.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IX-KEY
               FILE STATUS IS ST1.
       DATA DIVISION.
       FILE SECTION.
       FD IXF.
       01 IX-REC.
          05 IX-KEY PIC X(4).
       WORKING-STORAGE SECTION.
       01 ST1 PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT IXF
           MOVE "AB01" TO IX-KEY WRITE IX-REC
               INVALID KEY CONTINUE END-WRITE
           MOVE "AB02" TO IX-KEY WRITE IX-REC
               INVALID KEY CONTINUE END-WRITE
           MOVE "CD03" TO IX-KEY WRITE IX-REC
               INVALID KEY CONTINUE END-WRITE
           CLOSE IXF
           OPEN INPUT IXF
           MOVE "AB02" TO IX-KEY
           START IXF KEY IS NOT LESS THAN IX-KEY
               INVALID KEY DISPLAY "S1=INVALID"
           END-START
           PERFORM SHOW
           MOVE "AB02" TO IX-KEY
           START IXF KEY NOT < IX-KEY
               INVALID KEY DISPLAY "S2=INVALID"
           END-START
           PERFORM SHOW
           MOVE "AB01" TO IX-KEY
           START IXF KEY IS GREATER THAN IX-KEY
               INVALID KEY DISPLAY "S3=INVALID"
           END-START
           PERFORM SHOW
           MOVE "AB05" TO IX-KEY
           START IXF KEY IS GREATER THAN OR EQUAL TO IX-KEY
               INVALID KEY DISPLAY "S4=INVALID"
           END-START
           PERFORM SHOW
           MOVE "AB05" TO IX-KEY
           START IXF KEY >= IX-KEY
               INVALID KEY DISPLAY "S5=INVALID"
           END-START
           PERFORM SHOW
           MOVE "CD03" TO IX-KEY
           START IXF KEY IS EQUAL TO IX-KEY
               INVALID KEY DISPLAY "S6=INVALID"
           END-START
           PERFORM SHOW
           CLOSE IXF
           EXIT PROGRAM.
       SHOW.
           READ IXF NEXT RECORD
               AT END DISPLAY "EOF"
           END-READ
           DISPLAY IX-KEY "|" ST1.
       END PROGRAM PB333GRO.
