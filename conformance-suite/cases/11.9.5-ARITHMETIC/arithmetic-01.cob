      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: l1c01-arithmetic-no-alternative
      *> rules: [FMT-11.9.5.1]
      *> portable: unverified
      *>---
      *> ISO §2023:11.9.5.1 format — ARITHMETIC IS with NO alternative
      *> THE FORMAT: ARITHMETIC IS {NATIVE | STANDARD-BINARY |
      *> STANDARD-DECIMAL}; the braces require one alternative, so
      *> "ARITHMETIC IS." is not a clause. (The 2002 format, ARITHMETIC
      *> IS {NATIVE | STANDARD}, likewise requires one.)
      *>   cite.py --check 11.9.5.1 "STANDARD-DECIMAL"
      *>     -> OK §2023:11.9.5.1 (General format)
      *> The OPTIONS paragraph is otherwise valid; the missing phrase is
      *> a parse error; COBOL5506 names the alternatives expected (PB3428).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C01J.
       OPTIONS.
           ARITHMETIC IS.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
      *>--- test
      *> id: l1c01-arithmetic-two-alternatives
      *> rules: [FMT-11.9.5.1]
      *> portable: unverified
      *>---
      *> ISO §2023:11.9.5.1 format — ARITHMETIC IS with TWO alternatives
      *> THE FORMAT: ARITHMETIC IS {NATIVE | STANDARD-BINARY |
      *> STANDARD-DECIMAL} with plain braces (no choice indicators), so
      *> exactly ONE alternative shall be selected.
      *>   cite.py --check 11.9.5.1 "STANDARD-DECIMAL"
      *>     -> OK §2023:11.9.5.1 (General format)
      *> NATIVE alone and STANDARD-DECIMAL alone are each legal at
      *> 2014/2023 (2014/l1c01_arithmetic_clause_forms); writing both is
      *> the only defect. The second phrase is an unexpected token in
      *> the OPTIONS paragraph: parse error COBOL0001 (no period
      *> written before it lets it follow, kb/Work PB3832).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C01I.
       OPTIONS.
           ARITHMETIC IS NATIVE STANDARD-DECIMAL.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
      *>--- test
      *> id: l1c01_arithmetic_clause_forms
      *> rules: [FMT-11.9.5.1]
      *> accept: [2014]
      *> portable: unverified
      *>---
      *> ISO §2023:11.9.5.1 format — ARITHMETIC [IS] {NATIVE |
      *> STANDARD-DECIMAL}, IS optional, one alternative per clause
      *> THE FORMAT: ARITHMETIC IS {NATIVE | STANDARD-BINARY |
      *> STANDARD-DECIMAL}; ARITHMETIC and the three phrases are
      *> underlined, IS is NOT (optional); plain braces = exactly one.
      *>   cite.py --check 11.9.5.1 "STANDARD-DECIMAL"
      *>     -> OK §2023:11.9.5.1 (General format)
      *>   cite.py --check 11.9.5.2 "If the STANDARD-DECIMAL phrase is
      *>     specified, the techniques used in handling arithmetic
      *>     expressions, arithmetic statements, the SUM clause, and
      *>     integer and numeric functions shall be as described for
      *>     standard-decimal arithmetic" -> OK §2023:11.9.5.2 GR3
      *>   cite.py --check 11.9.5.2 "If the ARITHMETIC clause is not
      *>     specified in this source element or a containing source
      *>     element" -> OK §2023:11.9.5.2 GR4
      *>   cite.py --check 15.84.4 "When standard-decimal arithmetic is
      *>     in effect, the returned value is the absolute value of the
      *>     exact square root of argument-1 rounded to 34 digits"
      *>     -> OK §2023:15.84.4 RV2
      *>   cite.py --check 15.84.4 "When native arithmetic is in effect,
      *>     the returned value is the absolute value of the
      *>     approximation of the square root" -> OK §2023:15.84.4 RV4
      *> STANDARD-BINARY is the documented processor-dependent decline
      *> (A.3 item 2, docs/CONFORMANCE.md, COBOL0806); not used here.
      *> 2014 dir: STANDARD-DECIMAL first exists in 2014.
      *> Each source element has its own OPTIONS paragraph (§2023:11.9.5.2 4
      *> names "this source element or a containing source element");
      *> the contained programs override the outer program's clause.
      *> DERIVATION of every .out line:
      *>   sqrt(2) = 1.41421356237309504880168872420969807...; to 34
      *>   digits (the next digit is 0, so every rounding mode keeps it)
      *>   1.414213562373095048801688724209698; MOVE into 9V9(30)
      *>   truncates to 30 decimals -> 1414213562373095048801688724209.
      *>   OUTER  ARITHMETIC NATIVE (IS omitted): native approximation
      *>          is implementor-defined: only a 1E-6 window is pinned
      *>          -> OUTER-NATIVE WINDOW-OK
      *>   L1C01H1 ARITHMETIC STANDARD-DECIMAL (IS omitted)
      *>          -> SD-NOIS 1414213562373095048801688724209
      *>   L1C01H2 ARITHMETIC IS STANDARD-DECIMAL
      *>          -> SD-IS 1414213562373095048801688724209
      *>   L1C01H3 ARITHMETIC IS NATIVE -> NAT-IS WINDOW-OK
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C01H.
       OPTIONS.
           ARITHMETIC NATIVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9V9(30).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE W = FUNCTION SQRT(2)
           IF W >= 1.414213 AND W <= 1.414214
               DISPLAY "OUTER-NATIVE WINDOW-OK"
           ELSE
               DISPLAY "OUTER-NATIVE BAD " W
           END-IF
           CALL "L1C01H1"
           CALL "L1C01H2"
           CALL "L1C01H3"
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C01H1.
       OPTIONS.
           ARITHMETIC STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9V9(30).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE W = FUNCTION SQRT(2)
           DISPLAY "SD-NOIS " W
           GOBACK.
       END PROGRAM L1C01H1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C01H2.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9V9(30).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE W = FUNCTION SQRT(2)
           DISPLAY "SD-IS " W
           GOBACK.
       END PROGRAM L1C01H2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C01H3.
       OPTIONS.
           ARITHMETIC IS NATIVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9V9(30).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE W = FUNCTION SQRT(2)
           IF W >= 1.414213 AND W <= 1.414214
               DISPLAY "NAT-IS WINDOW-OK"
           ELSE
               DISPLAY "NAT-IS BAD " W
           END-IF
           GOBACK.
       END PROGRAM L1C01H3.
       END PROGRAM L1C01H.
      *>--- test
      *> id: l1_native_arithmetic_intermediate
      *> rules: [GR-11.9.5.2-1, DOC-A.1-123]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> ISO 8.8.1.3 Native arithmetic - the TECHNIQUES and the
      *> INTERMEDIATE DATA ITEM (Annex A.1 item 123; docs/CONFORMANCE.md
      *> row 123).
      *> 8.8.1.3: "Native arithmetic is an implementor-defined method of
      *> evaluating an arithmetic expression, an arithmetic statement,
      *> the SUM clause, and all integer and numeric functions. Native
      *> arithmetic is in effect when the ARITHMETIC IS NATIVE clause is
      *> specified in the OPTIONS paragraph or no ARITHMETIC clause is
      *> specified. The implementor shall specify techniques used for
      *> native arithmetic."  14.7.7 rule 4a names what is being
      *> specified: "If any form of standard arithmetic is in effect, a
      *> standard intermediate data item of the form appropriate to that
      *> mode of arithmetic is used. Otherwise, an implementor-defined
      *> intermediate data item is used."  WiseOwl COBOL's is a scaled
      *> Int128 - a 128-bit two's-complement unscaled value with a
      *> compile-time decimal scale.
      *>
      *> WHY THESE VALUES MEASURE THAT AND NOT SOMETHING WEAKER. 14.7.7
      *> rule 2a fixes the domain the standard REQUIRES native
      *> arithmetic to handle for ADD, DIVIDE, MULTIPLY and SUBTRACT
      *> when no operand is an intrinsic function, a binary- or float-
      *> usage item, or a floating-point literal: "the composite of
      *> operands shall not contain more than 31 digits", the composite
      *> being "a hypothetical data item resulting from the
      *> superimposition of specified operands in a statement aligned on
      *> their decimal points". Every statement below sits exactly ON
      *> that 31-digit boundary with none of the excluded operand kinds,
      *> so an implementation whose intermediate cannot hold the
      *> boundary is non-conforming rather than merely different - and
      *> the values below are the arithmetic identities, not a rendering
      *> of the carrier.
      *> MUL31 (10**16 - 1) * (10**15 - 1) = 10**31 - 11*10**15 + 1, a
      *>       31-digit exact product; composite 16/15/31 = 31 digits. A
      *>       64-bit intermediate wraps; a 28-digit decimal one
      *>       overflows (its ceiling is about 7.9E+28); binary64 loses
      *>       every digit past the 17th. Only an exact carrier of at
      *>       least 104 bits answers 9999999999999989000000000000001.
      *> MULSC the SCALE half: 999999999999.999999 * 999999.9999,
      *>       composite 18 integer plus 10 fraction = 28 digits,
      *>       product exact at 999999999899999999.0000000001. An
      *>       intermediate that carried the value as a float, or that
      *>       rescaled before multiplying, cannot end in ...0000000001.
      *> ADD31 the aligned-sum half at the same boundary: (10**31 - 2) +
      *>       1, composite 31 digits.
      *> The ARITHMETIC clause is written explicitly so the file names
      *> the mode it measures; 11.9.5.2 GR4 ("If the ARITHMETIC clause
      *> is not specified in this source element or a containing source
      *> element, it is as if the ARITHMETIC clause were specified with
      *> the NATIVE phrase") makes the no-clause default the same mode,
      *> and that arm is what the rest of the corpus compiles under.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1NATARI.
       OPTIONS.
           ARITHMETIC IS NATIVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A16 PIC 9(16) VALUE 9999999999999999.
       01 B15 PIC 9(15) VALUE 999999999999999.
       01 R31 PIC 9(31).
       01 P18 PIC 9(12)V9(6) VALUE 999999999999.999999.
       01 Q10 PIC 9(6)V9(4) VALUE 999999.9999.
       01 S28 PIC 9(18)V9(10).
       01 T31 PIC 9(31) VALUE 9999999999999999999999999999998.
       PROCEDURE DIVISION.
       MAIN.
           MULTIPLY A16 BY B15 GIVING R31
           DISPLAY "MUL31=" R31
           MULTIPLY P18 BY Q10 GIVING S28
           DISPLAY "MULSC=" S28
           ADD 1 TO T31
           DISPLAY "ADD31=" T31
           GOBACK.
       END PROGRAM L1NATARI.
      *>--- test
      *> id: pb1509_sum_counter_wide_standard_decimal
      *> rules: [GR-11.9.5.2-3]
      *> accept: [2014]
      *> portable: unverified
      *>---
      *> kb/Work PB1509 - the SUM arm of ARITHMETIC IS STANDARD-DECIMAL.
      *> "If the STANDARD-DECIMAL phrase is specified, the techniques
      *> used in handling arithmetic expressions, arithmetic statements,
      *> the SUM clause, and integer and numeric functions shall be as
      *> described for standard-decimal arithmetic"
      *>   cite.py: OK  §2023:11.9.5.2 GR3  (General rules)
      *> The report engine accumulated every sum counter through a C#
      *> `(long)` cast, so a 20-digit addend wrapped modulo 2^64 under
      *> STANDARD-DECIMAL exactly as under NATIVE.
      *> "The number of decimal digits in the sum counter, both
      *> integral and fractional, is derived from the corresponding
      *> number of digits, excluding insertion editing characters, in
      *> the PICTURE clause of the entry containing the SUM clause."
      *>   cite.py: OK  §2023:13.18.54.4 GR1  (General rules)
      *> "The adding is consistent with the general rules of the ADD
      *> statement with the ON SIZE ERROR phrase or, in the case of an
      *> arithmetic expression, the COMPUTE statement with the ON SIZE
      *> ERROR phrase."
      *>   cite.py: OK  §2023:13.18.54.4 GR3  (General rules)
      *> Every value below is exact in a 34-digit standard-decimal
      *> intermediate (§2023:8.8.1.5.2), so no rounding intervenes.
      *>
      *> DERIVATION (two GENERATEs, then TERMINATE prints CF FINAL):
      *> S1  PIC 9(20) SUM WS-A WS-A - four additions of 6E18:
      *>     24000000000000000000.
      *> S2  PIC 9(21) SUM WS-B * 3 - an arithmetic-expression addend,
      *>     twice 3 x 12345678901234567890 = 74074073407407407340,
      *>     printed in 21 digit positions: 074074073407407407340.
      *> S3  PIC 9(20) SUM WS-D - 6E19, then 1.2E20 is 21 digits: a
      *>     size error, so the printable item is SPACES (GR4).
      *> CTR PIC 9(22) SUM WS-B, named: 24691357802469135780 after the
      *>     two GENERATEs; ADD 1E21 TO CTR (GR12) gives
      *>     1024691357802469135780.
      *> Only non-blank lines are displayed, with their line number.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1509S.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb1509s.txt".
           SELECT CHK ASSIGN TO "pb1509s.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-1.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-A    PIC 9(19) VALUE 6000000000000000000.
       01  WS-B    PIC 9(20) VALUE 12345678901234567890.
       01  WS-D    PIC 9(20) VALUE 60000000000000000000.
       01  WS-W    PIC 9(22) VALUE 0.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LN   PIC 99    VALUE 0.
       01  WS-LINE PIC X(40) VALUE SPACES.
       REPORT SECTION.
       RD  R-1 CONTROL IS FINAL.
       01  DE-1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X(3) VALUE "DET".
       01  CF-F TYPE CONTROL FOOTING FINAL.
           02  LINE PLUS 1.
               03  COLUMN 1  PIC 9(20) SUM WS-A WS-A.
           02  LINE PLUS 1.
               03  COLUMN 1  PIC 9(21) SUM WS-B * 3.
           02  LINE PLUS 1.
               03  COLUMN 1  PIC 9(20) SUM WS-D.
               03  COLUMN 22 PIC X VALUE "|".
           02  LINE PLUS 1.
               03  CTR COLUMN 1 PIC 9(22) SUM WS-B.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R-1.
           GENERATE DE-1.
           GENERATE DE-1.
           ADD 1000000000000000000000 TO CTR.
           MOVE CTR TO WS-W.
           DISPLAY "CTR=" WS-W.
           TERMINATE R-1.
           CLOSE PRT.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           IF WS-I > 0
               PERFORM SHOW-LINE
           END-IF.
           GOBACK.
       TAKE-BYTE.
           IF CHK-REC = X"0A"
               PERFORM SHOW-LINE
           ELSE
               IF CHK-REC NOT = X"0D" AND CHK-REC NOT = X"0C"
                   ADD 1 TO WS-I
                   MOVE CHK-REC TO WS-LINE(WS-I:1)
               END-IF
           END-IF.
       SHOW-LINE.
           ADD 1 TO WS-LN.
           IF WS-LINE NOT = SPACES
               DISPLAY "LINE " WS-LN " [" WS-LINE(1:22) "]"
           END-IF.
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
       END PROGRAM PB1509S.
      *>--- test
      *> id: pb6730_sum_clause_native_refused_85
      *> rules: [GR-11.9.5.2-4]
      *> portable: unverified
      *>---
      *> kb/Work PB6730 - REFUSED BELOW 2002: the OPTIONS paragraph and its ARITHMETIC clause are 2002 syntax, so the
      *> program of the accepted test of the same name is refused at COBOL-85 (no ARITHMETIC clause). The accepted
      *> test is pb6730_sum_clause_native_under_standard; the report SUM clause is an operation of native
      *> arithmetic under ARITHMETIC IS STANDARD when an addend has a
      *> native usage (here FLOAT-LONG).
      *> "Standard arithmetic is a standard method of evaluating an
      *> arithmetic expression, an arithmetic statement, the SUM clause,
      *> and certain integer and numeric functions"
      *>   cite.py: OK  §2002:8.8.1.3  (Standard arithmetic)
      *> and, in the same clause, a data item "described with a usage of
      *> binary-char, binary-short, binary-long, binary-double,
      *> float-short, float-long, or float-extended" that is an operand
      *> in the SUM clause is evaluated by native arithmetic
      *>   cite.py: OK  §2014:8.8.1.3  (Standard arithmetic)
      *>
      *> DERIVATION. FL is FLOAT-LONG 0.1 (IEEE binary64
      *> 0.1000000000000000055511151231257827). Three native additions
      *> give the binary64 sum 0.3000000000000000444089209850062616, the
      *> value printed 0.30000000000000004, stored in the counter's 17
      *> decimals as 030000000000000004 (digits, point implied).
      *> Standard decimal arithmetic would give the exact 0.3
      *> (030000000000000000), which is the defect: the SUM clause
      *> ignored the native operand.
      *> S1  SUM FL: the driven arm (an addition at each GENERATE).
      *> S2  SUM SRC: the rolled arm (SRC's SOURCE is the FLOAT-LONG
      *>     item, added when the detail group is processed).
      *> Each counter is displayed before TERMINATE, so the value is the
      *> counter's content (§2023:13.18.54.4 GR5 and GR12), and compared
      *> with ACC, the same three additions by the ADD statement, which
      *> §2002:8.8.1.3 also makes native for a FLOAT-LONG operand.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6730R.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb6730r.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01  FL   USAGE FLOAT-LONG VALUE 0.1.
       01  ACC  PIC 9V9(17) VALUE 0.
       REPORT SECTION.
       RD  R-1 CONTROLS ARE FINAL.
       01  DET TYPE DETAIL LINE PLUS 1.
           05  SRC COLUMN 1 PIC 9V9(17) SOURCE FL.
       01  CFT TYPE CONTROL FOOTING FINAL LINE PLUS 1.
           05  S1 COLUMN 1 PIC 9V9(17) SUM FL.
           05  S2 COLUMN 22 PIC 9V9(17) SUM SRC.
       PROCEDURE DIVISION.
           OPEN OUTPUT PRT
           INITIATE R-1
           PERFORM 3 TIMES
              GENERATE DET
              ADD FL TO ACC
           END-PERFORM
           DISPLAY "S1=" S1
           DISPLAY "S2=" S2
           DISPLAY "ACC=" ACC
           IF S1 = ACC
              DISPLAY "S1 EQUALS ACC"
           ELSE
              DISPLAY "S1 DIFFERS"
           END-IF
           TERMINATE R-1
           CLOSE PRT
           STOP RUN.
      *>--- test
      *> id: pb6730_sum_clause_native_under_standard
      *> rules: [GR-11.9.5.2-4]
      *> accept: [2002, 2014]
      *> portable: unverified
      *>---
      *> kb/Work PB6730 - the report SUM clause is an operation of native
      *> arithmetic under ARITHMETIC IS STANDARD when an addend has a
      *> native usage (here FLOAT-LONG).
      *> "Standard arithmetic is a standard method of evaluating an
      *> arithmetic expression, an arithmetic statement, the SUM clause,
      *> and certain integer and numeric functions"
      *>   cite.py: OK  §2002:8.8.1.3  (Standard arithmetic)
      *> and, in the same clause, a data item "described with a usage of
      *> binary-char, binary-short, binary-long, binary-double,
      *> float-short, float-long, or float-extended" that is an operand
      *> in the SUM clause is evaluated by native arithmetic
      *>   cite.py: OK  §2014:8.8.1.3  (Standard arithmetic)
      *>
      *> DERIVATION. FL is FLOAT-LONG 0.1 (IEEE binary64
      *> 0.1000000000000000055511151231257827). Three native additions
      *> give the binary64 sum 0.3000000000000000444089209850062616, the
      *> value printed 0.30000000000000004, stored in the counter's 17
      *> decimals as 030000000000000004 (digits, point implied).
      *> Standard decimal arithmetic would give the exact 0.3
      *> (030000000000000000), which is the defect: the SUM clause
      *> ignored the native operand.
      *> S1  SUM FL: the driven arm (an addition at each GENERATE).
      *> S2  SUM SRC: the rolled arm (SRC's SOURCE is the FLOAT-LONG
      *>     item, added when the detail group is processed).
      *> Each counter is displayed before TERMINATE, so the value is the
      *> counter's content (§2023:13.18.54.4 GR5 and GR12), and compared
      *> with ACC, the same three additions by the ADD statement, which
      *> §2002:8.8.1.3 also makes native for a FLOAT-LONG operand.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6730A.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb6730a.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01  FL   USAGE FLOAT-LONG VALUE 0.1.
       01  ACC  PIC 9V9(17) VALUE 0.
       REPORT SECTION.
       RD  R-1 CONTROLS ARE FINAL.
       01  DET TYPE DETAIL LINE PLUS 1.
           05  SRC COLUMN 1 PIC 9V9(17) SOURCE FL.
       01  CFT TYPE CONTROL FOOTING FINAL LINE PLUS 1.
           05  S1 COLUMN 1 PIC 9V9(17) SUM FL.
           05  S2 COLUMN 22 PIC 9V9(17) SUM SRC.
       PROCEDURE DIVISION.
           OPEN OUTPUT PRT
           INITIATE R-1
           PERFORM 3 TIMES
              GENERATE DET
              ADD FL TO ACC
           END-PERFORM
           DISPLAY "S1=" S1
           DISPLAY "S2=" S2
           DISPLAY "ACC=" ACC
           IF S1 = ACC
              DISPLAY "S1 EQUALS ACC"
           ELSE
              DISPLAY "S1 DIFFERS"
           END-IF
           TERMINATE R-1
           CLOSE PRT
           GOBACK.
       END PROGRAM PB6730A.
      *>--- test
      *> id: pb6744_sum_rolled_addend_other_report_native
      *> rules: [GR-11.9.5.2-4]
      *> accept: [2002, 2014]
      *> portable: unverified
      *>---
      *> kb/Work PB6744 - a SUM clause whose rolled addend is an entry of
      *> ANOTHER report description (§2023:13.18.54.3 SR4g) whose SOURCE
      *> names a FLOAT-LONG table element subscripted by that entry's
      *> VARYING counter is still an operation of native arithmetic under
      *> ARITHMETIC IS STANDARD:
      *> "Standard arithmetic is a standard method of evaluating an
      *> arithmetic expression, an arithmetic statement, the SUM clause,
      *> and certain integer and numeric functions"
      *>   cite.py: OK  §2002:8.8.1.3  (Standard arithmetic)
      *> DERIVATION. Each GENERATE DETA presents FLT(1..3), three
      *> FLOAT-LONG 0.1 (binary64 0.1000000000000000055511151231257827),
      *> and each presentation adds to SA (RA, SRCA's own report) and to
      *> SB (RB, which names SRCA OF RA). Three presentations make nine
      *> native additions: the binary64 running sum
      *> 0.8999999999999999 (the exact value of that double is
      *> 0.899999999999999911182158029987), stored in the counters' 17
      *> decimals as 0.89999999999999991. Standard decimal arithmetic
      *> would give the exact 0.9 (0.90000000000000000). ACC is the same
      *> nine additions by the ADD statement, native by the same clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6744A.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PA ASSIGN TO "pb6744a.txt".
           SELECT PB ASSIGN TO "pb6744b.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PA REPORT IS RA.
       FD  PB REPORT IS RB.
       WORKING-STORAGE SECTION.
       01  TBL.
           05  FLT USAGE FLOAT-LONG VALUE 0.1 OCCURS 3 TIMES.
       01  ACC  PIC 9V9(17) VALUE 0.
       01  I    PIC 9.
       REPORT SECTION.
       RD  RA CONTROLS ARE FINAL.
       01  DETA TYPE DETAIL LINE PLUS 1.
           05  SRCA COLUMN 1 PIC 9V9(17) OCCURS 3 TIMES STEP 20
               VARYING K FROM 1 BY 1 SOURCE FLT(K).
       01  CFA TYPE CONTROL FOOTING FINAL LINE PLUS 1.
           05  SA COLUMN 1 PIC 9V9(17) SUM SRCA.
       RD  RB CONTROLS ARE FINAL.
       01  DETB TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC 9 VALUE 1.
       01  CFB TYPE CONTROL FOOTING FINAL LINE PLUS 1.
           05  SB COLUMN 1 PIC 9V9(17) SUM SRCA OF RA.
       PROCEDURE DIVISION.
           OPEN OUTPUT PA PB
           INITIATE RA RB
           PERFORM 3 TIMES
              GENERATE DETA
              PERFORM VARYING I FROM 1 BY 1 UNTIL I > 3
                 ADD FLT(I) TO ACC
              END-PERFORM
           END-PERFORM
           DISPLAY "SA=" SA
           DISPLAY "SB=" SB
           DISPLAY "ACC=" ACC
           IF SB = ACC
              DISPLAY "SB EQUALS ACC"
           ELSE
              DISPLAY "SB DIFFERS"
           END-IF
           TERMINATE RA RB
           CLOSE PA PB
           GOBACK.
       END PROGRAM PB6744A.
