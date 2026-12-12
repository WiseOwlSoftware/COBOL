      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-VI_6_20_2
      *> rules: [1985-FMT-VI.6.20.2]
      *> accept: [85]
      *>---
      *> §1985:VI.6.20.2 (THE MULTIPLY STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MULT1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9 VALUE 3.
       01  B PIC 99 VALUE 4.
       01  C PIC 99 VALUE 5.
       01  D PIC 999.
       01  B-E PIC Z9.
       01  C-E PIC Z9.
       01  D-E PIC ZZ9.
       PROCEDURE DIVISION.
       P1.
           MULTIPLY A BY B C
               ON SIZE ERROR DISPLAY "SIZE"
               NOT ON SIZE ERROR DISPLAY "OK"
           END-MULTIPLY.
           MOVE B TO B-E
           DISPLAY B-E.
           MOVE C TO C-E
           DISPLAY C-E.
           MULTIPLY 6 BY 7 GIVING D.
           MOVE D TO D-E
           DISPLAY D-E.
           EXIT PROGRAM.
       END PROGRAM MULT1.
      *>--- test
      *> id: 1985-FMT-VI_6_20_2-not-on-size-error-first
      *> rules: [1985-FMT-VI.6.20.2]
      *> portable: unverified
      *>---
      *> A refusal at 85. §1985:VI.6.20.2 prints MULTIPLY's
      *> [ ON SIZE ERROR imperative-statement-1 ] before its
      *> [ NOT ON SIZE ERROR imperative-statement-2 ], and
      *> §1985:IV.2.1 requires the clauses "in the sequence given in
      *> the general format" (both cite.py --check OK). The program
      *> writes the NOT phrase first, so WiseOwl refuses it at 85 with
      *> COBOL0900 at its ON SIZE ERROR (the free order is ISO/IEC
      *> 1989:2002 Annex F.2's relaxation); a compiler that accepts it
      *> fails. The printed order runs in 1985-FMT-VI_6_20_2
      *> (registrar re-read, 2026-11-15).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RR85M2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 99 VALUE 50.
       01  R PIC 99 VALUE 0.
       PROCEDURE DIVISION.
       P1.
           MULTIPLY 2 BY A NOT ON SIZE ERROR DISPLAY "OK"
               ON SIZE ERROR DISPLAY "SE" END-MULTIPLY
           STOP RUN.
      *>--- test
      *> id: 1985-FMT-VI_6_20_2-function-operand-m3
      *> rules: [1985-FMT-VI.6.20.2, 1985-SR-IV.4.3.8.3.3-4]
      *> portable: unverified
      *>---
      *> A refusal at 85. §1985:VI.6.20.2 writes MULTIPLY's
      *> identifier-1 as an identifier, and §1985:IV.4.3.8.3.3
      *> SR4 says a numeric or integer function "may be used only
      *> in an arithmetic expression" (both cite.py --check OK); an
      *> arithmetic statement's operand is not one. The program writes
      *> FUNCTION INTEGER (2.5) there, so WiseOwl refuses it at 85
      *> with COBOL0900 at the function; a compiler that accepts it
      *> fails (registrar re-read, 2026-11-15; the landed fix is
      *> kb/Work PB5108).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RR85M3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 99 VALUE 50.
       01  R PIC 99 VALUE 0.
       PROCEDURE DIVISION.
       P1.
           MULTIPLY FUNCTION INTEGER (2.5) BY A
           STOP RUN.
      *>--- test
      *> id: g85_bf14_05
      *> rules: [1985-GR-VI.6.20.4-1, 1985-GR-VI.6.20.4-2, 1985-GR-VI.6.20.4-3]
      *> accept: [85]
      *>---
      *> §1985:VI.6.20.4 GR1 - format 1: identifier-1 is stored in a
      *> temporary that multiplies each identifier-2 left to right. L1
      *> (09 12 15) fails if A is re-read after it becomes 09 (36, 45).
      *> §1985:VI.6.20.4 GR2 - format 2: the product is stored in each
      *> identifier-3. L2 fails if a receiver is skipped; L3 if a numeric
      *> edited receiver is not filled; L4 if V, an operand and a receiver,
      *> is stored before the product reaches X.
      *> §1985:VI.6.20.4 GR3 - the ROUNDED, ON SIZE ERROR, multiple-result
      *> and scope paragraphs apply to MULTIPLY (§1985:VI.6.4.1,
      *> §1985:VI.6.4.2, §1985:VI.6.4.6, scope of statements IV-40).
      *> L5 fails without rounding (4); L6/L7 if the size
      *> error on W is missed, W is changed, or P (no size error) is not
      *> stored; L8 if NOT ON SIZE ERROR is not taken; L9 if END-MULTIPLY
      *> does not end the conditional MULTIPLY inside the IF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF1405.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 99 VALUE 3.
       01 B PIC 99 VALUE 4.
       01 C PIC 99 VALUE 5.
       01 X PIC 99 VALUE 0.
       01 Y PIC 99 VALUE 0.
       01 ED PIC ZZ9.
       01 V PIC 9 VALUE 3.
       01 V2 PIC 9 VALUE 3.
       01 P PIC 99 VALUE 5.
       01 W PIC 99 VALUE 50.
       01  A-E PIC Z9.
       01  B-E PIC Z9.
       01  C-E PIC Z9.
       01  X-E PIC Z9.
       01  Y-E PIC Z9.
       01  V-E PIC X.
       01  V2-E PIC X.
       01  P-E PIC Z9.
       01  W-E PIC Z9.
       PROCEDURE DIVISION.
       P1.
           MULTIPLY A BY A B C.
           MOVE A TO A-E
           MOVE B TO B-E
           MOVE C TO C-E
           DISPLAY "L1 " A-E " " B-E " " C-E.
           MULTIPLY 6 BY 7 GIVING X Y.
           MOVE X TO X-E
           MOVE Y TO Y-E
           DISPLAY "L2 " X-E " " Y-E.
           MULTIPLY 3 BY 4 GIVING ED.
           DISPLAY "L3 " ED.
           MULTIPLY V BY 3 GIVING V X.
           MOVE V TO V-E
           MOVE X TO X-E
           DISPLAY "L4 " V-E " " X-E.
           MULTIPLY 1.5 BY V2 ROUNDED.
           MOVE V2 TO V2-E
           DISPLAY "L5 " V2-E.
           MULTIPLY 10 BY P W
               ON SIZE ERROR DISPLAY "L6 SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "L6 NO SIZE ERROR"
           END-MULTIPLY.
           MOVE P TO P-E
           MOVE W TO W-E
           DISPLAY "L7 " P-E " " W-E.
           MULTIPLY 2 BY 4 GIVING X
               ON SIZE ERROR DISPLAY "L8 SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "L8 NO SIZE ERROR"
           END-MULTIPLY.
           IF X = 8
               MULTIPLY 2 BY X
                   ON SIZE ERROR DISPLAY "L9 SIZE ERROR"
               END-MULTIPLY
               MOVE X TO X-E
               DISPLAY "L9 " X-E
           END-IF.
           EXIT PROGRAM.
       END PROGRAM G85BF1405.
      *>--- test
      *> id: 1985-SR-VI_6_20_3-3
      *> rules: [1985-SR-VI.6.20.3-3]
      *> portable: unverified
      *>---
      *> §1985:VI.6.20.3 SR3 (THE MULTIPLY STATEMENT). A refusal: the
      *> rule forbids line 13 of the program below, and WiseOwl refuses
      *> it at 85 with COBOL0805 there; a compiler that accepts it
      *> fails. Placed from written and run by the 1985 audit's drafts
      *> pass (a draft that mismatched on an older build, re-run to
      *> MATCH with its expectation unchanged, witnesses-85g) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MULT18.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9 VALUE 2.
       01  B PIC 9 VALUE 3.
       01  C PIC 9(10).
       01  D PIC V9(9).
       01  E PIC 9(9).
       PROCEDURE DIVISION.
       P1.
           MULTIPLY A BY B GIVING C D.
           STOP RUN.
