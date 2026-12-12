      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb1406-concat-operand-not-literal
      *> rules: [FMT-8.8.3.1]
      *> portable: unverified
      *>---
      *> kb/Work PB1406 - ISO 8.8.3.1: the operands of a concatenation
      *> expression are literal-1 and literal-2. The only words that
      *> stand for a literal are a constant-name (13.10.3 SR2) and a
      *> symbolic-character (12.3.7.4 GR11); W-Y is a data-name, so it
      *> is not an operand: COBOL2473.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEG1406NLT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-Y PIC X(4) VALUE "ABCD".
       01 W-X PIC X(8).
       PROCEDURE DIVISION.
       MAIN.
           MOVE "X" & W-Y TO W-X.
           DISPLAY W-X.
           STOP RUN.
      *>--- test
      *> id: literal_concat
      *> rules: [GR-8.8.3.3-2, FMT-8.8.3.1]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> ISO §2023:8.8.3 concatenation expressions — the & operator (2002).
      *> §2023:8.8.3.3 GR3: a concatenation expression is EQUIVALENT to a
      *> literal of the same class and value and may be used anywhere a
      *> literal of that class may be used — folded at COMPILE time
      *> (ConcatFolder); no runtime operator exists. Covers every legal
      *> class pairing (§2023:8.8.3.2 SR1): alphanumeric & alphanumeric
      *> (incl. the X"…" hex format, §2023:8.3.3.2), national & national,
      *> boolean & boolean, and figurative-constant operands (one
      *> character each, §2023:8.3.3.6.4 GR3a; both-figurative => class
      *> alphanumeric, §2023:8.8.3.3 GR1b). Positions: VALUE clauses (01 +
      *> level-88), MOVE / DISPLAY / IF / EVALUATE operands, and
      *> FUNCTION LENGTH over a concatenated result (§2023:15.50).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LITCONCATP10CC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-ALNUM  PIC X(6) VALUE "AB" & "CD".
       01 W-MOVE   PIC X(6).
          88 IS-WXYZ VALUE "WX" & "YZ".
       01 W-NAT    PIC N(4) VALUE N"AB" & N"CD".
       01 W-BOOL   PIC 1(4) VALUE B"01" & B"10".
       01 W-LEN    PIC 99.
       PROCEDURE DIVISION.
       MAIN.
      *> VALUE-clause folds: alphanumeric, national, boolean.
           DISPLAY "V-ALNUM=" W-ALNUM.
           DISPLAY "V-NAT=" W-NAT.
           DISPLAY "V-BOOL=" W-BOOL.
      *> Procedure-statement folds: MOVE source, DISPLAY operand, a
      *> level-88 VALUE concat proving the folded 88 comparison.
           MOVE "WX" & "YZ" TO W-MOVE.
           DISPLAY "MOVE=" W-MOVE.
           IF IS-WXYZ DISPLAY "88-TRUE" END-IF.
           DISPLAY "DISP=" "no" & "table".
      *> Figurative operands are ONE character each (§2023:8.3.3.6.4 GR3a).
           DISPLAY "FIG=" "A" & SPACE & "B" & QUOTE & ZERO.
      *> X"…" is the hex FORMAT of the alphanumeric literal (§2023:8.3.3.2)
      *> — it concatenates as class alphanumeric.
           MOVE X"4142" & "CD" TO W-MOVE.
           DISPLAY "HEX=" W-MOVE.
      *> Boolean concatenation in a relation (§2023:8.8.2 — the folded
      *> result IS a boolean literal) and with figurative ZERO.
           IF W-BOOL = B"01" & B"10" DISPLAY "BOOL-EQ" END-IF.
           MOVE B"1" & ZERO TO W-BOOL.
           DISPLAY "BOOL-FIG=" W-BOOL.
      *> A multi-operand chain ({lit | concat-expr} & lit, §2023:8.8.3.1).
           MOVE "A" & "B" & "C" & "D" & "E" TO W-MOVE.
           DISPLAY "CHAIN=" W-MOVE.
      *> FUNCTION LENGTH over the §2023:8.8.3.3 GR3 equivalent literal.
           COMPUTE W-LEN = FUNCTION LENGTH("AB" & "CD").
           DISPLAY "LEN=" W-LEN.
      *> EVALUATE selection against a folded literal.
           EVALUATE W-ALNUM
               WHEN "AB" & "CD" DISPLAY "EVAL-HIT"
               WHEN OTHER DISPLAY "EVAL-MISS"
           END-EVALUATE.
           GOBACK.
       END PROGRAM LITCONCATP10CC.
      *>--- test
      *> id: pb5543_concat_national_symbolic_character
      *> rules: [SR-8.8.3.2-1, GR-8.8.3.3-1, GR-8.8.3.3-2]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> kb/Work PB5543. A symbolic-character declared SYMBOLIC
      *> CHARACTERS FOR NATIONAL is a figurative constant whose value
      *> is a national character (2023:12.3.7.4 GR11 c), so it takes
      *> the class of its partner (2023:8.8.3.3 GR1 a) only where that
      *> class is national.
      *>   SYM-N = ordinal 67 of the native national set = "B" (ordinal
      *>   n is code unit n-1), SYM-A = ordinal 66 = "A".
      *>   N"X" & SYM-N         = XB, class national
      *>   SYM-N & N"X"         = BX, class national
      *>   N"X" & SYM-N & SYM-A = XBA: SYM-A, an alphanumeric figurative,
      *>                          takes the national class of its partner
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5543POS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS FOR NATIONAL SYM-N IS 67
           SYMBOLIC CHARACTERS SYM-A IS 66.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-N PIC N(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE N"X" & SYM-N TO W-N.
           DISPLAY "A=[" W-N "]".
           MOVE SYM-N & N"X" TO W-N.
           DISPLAY "B=[" W-N "]".
           MOVE N"X" & SYM-N & SYM-A TO W-N.
           DISPLAY "C=[" W-N "]".
           GOBACK.
       END PROGRAM PB5543POS.
