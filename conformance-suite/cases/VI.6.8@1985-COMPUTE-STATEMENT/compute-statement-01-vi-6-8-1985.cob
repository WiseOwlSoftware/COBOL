      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-VI_6_8_2
      *> rules: [1985-FMT-VI.6.8.2]
      *> accept: [85]
      *>---
      *> §1985:VI.6.8.2 (THE COMPUTE STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the triage of the drafts that did not
      *> match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CMPT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9 VALUE 0.
       01  B PIC 9V9 VALUE 0.
       01  B-ED PIC 9.9.
       01  C PIC 99 VALUE 5.
       01  A-E PIC X.
       01  C-E PIC Z9.
       PROCEDURE DIVISION.
       P1.
           COMPUTE A ROUNDED B = 7 / 2
               ON SIZE ERROR DISPLAY "SIZE1"
               NOT ON SIZE ERROR DISPLAY "OK1"
           END-COMPUTE.
           MOVE A TO A-E
           DISPLAY A-E.
           MOVE B TO B-ED.
           DISPLAY B-ED.
           COMPUTE C = 100
               ON SIZE ERROR DISPLAY "SIZE2"
               NOT ON SIZE ERROR DISPLAY "OK2"
           END-COMPUTE.
           MOVE C TO C-E
           DISPLAY C-E.
           EXIT PROGRAM.
       END PROGRAM CMPT.
      *>--- test
      *> id: pb5158-compute-not-before-on-85
      *> rules: [1985-FMT-VI.6.8.2]
      *> portable: unverified
      *>---
      *> kb/Work PB5158. A refusal at 85. §1985:VI.6.8.2 prints
      *> COMPUTE's [ ON SIZE ERROR imperative-statement-1 ] before
      *> its [ NOT ON SIZE ERROR imperative-statement-2 ], and
      *> §1985:IV.2.1: "Clauses must be written in the sequence
      *> given in the general formats. (Clauses that are optional
      *> must appear in the sequence shown if they are used.)"
      *> (cite.py --check OK). The program writes the NOT phrase
      *> first, so WiseOwl refuses it at 85 with COBOL0900 at its
      *> ON SIZE ERROR (the free order is ISO/IEC 1989:2002 Annex
      *> F.2 item 33's relaxation); a compiler that accepts it
      *> fails. The program with the phrases in the printed order
      *> is 1985-FMT-VI_6_8_2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5158CP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       P1.
           COMPUTE A = 100
               NOT ON SIZE ERROR DISPLAY "OK"
               ON SIZE ERROR DISPLAY "SIZE"
           END-COMPUTE.
           STOP RUN.
      *>--- test
      *> id: pb6868-compute-boolean-operator-size-error-85
      *> rules: [1985-FMT-VI.6.8.2]
      *> portable: unverified
      *>---
      *> kb/Work PB6868 item 4. A refusal at 85. §1985:VI.6.8.2
      *> prints one COMPUTE format, "COMPUTE identifier-1 ROUNDED =
      *> arithmetic-expression-1" with the SIZE ERROR phrases
      *> (cite.py --check OK); 1985 has no boolean operator and no
      *> boolean COMPUTE. The program writes B-AND, B-OR, B-XOR and
      *> B-NOT beside the SIZE ERROR phrases and ROUNDED, so WiseOwl
      *> refuses it at 85 with COBOL0900 at the operators, and
      *> with no rule of the later editions' boolean COMPUTE
      *> format; a compiler that accepts it fails. From 2002 the
      *> same statement is a boolean COMPUTE that prints no SIZE
      *> ERROR phrase: pb3830-compute-boolean-size-error.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6868BS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A    PIC 9(4).
       01  X    PIC 9(4) VALUE 1100.
       01  F    PIC X VALUE "-".
       PROCEDURE DIVISION.
       P1.
           COMPUTE A ROUNDED = X B-AND "1010"
               ON SIZE ERROR MOVE "E" TO F
               NOT ON SIZE ERROR MOVE "N" TO F
           END-COMPUTE.
           COMPUTE A = X B-OR "0011" ON SIZE ERROR MOVE "E" TO F.
           COMPUTE A = B-NOT X B-XOR "1111"
               NOT ON SIZE ERROR MOVE "N" TO F.
           STOP RUN.
      *>--- test
      *> id: 1985-GR-VI_6_8_4-1
      *> rules: [1985-GR-VI.6.8.4-1, 1985-GR-VI.6.8.1-p1]
      *> accept: [85]
      *>---
      *> §1985:VI.6.8.4 GR1 (THE COMPUTE STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CMPSNG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(3) VALUE 123.
       01 B PIC 9(3) VALUE 0.
       01 C PIC 9(3) VALUE 0.
       01  B-E PIC ZZ9.
       01  C-E PIC ZZ9.
       PROCEDURE DIVISION.
       P1.
           COMPUTE B = A.
           COMPUTE C = 456.
           MOVE B TO B-E
           DISPLAY B-E.
           MOVE C TO C-E
           DISPLAY C-E.
           EXIT PROGRAM.
       END PROGRAM CMPSNG.
      *>--- test
      *> id: g85_bf02_02
      *> rules: [1985-GR-VI.6.8.4-1, 1985-GR-VI.6.8.4-2]
      *> accept: [85]
      *>---
      *> §1985:VI.6.8.4 GR1 - an arithmetic expression that is a single
      *> identifier (GR1-A, GR1-C) or a single literal (GR1-B, GR1-D) sets
      *> identifier-1 to that value, through numeric, numeric edited and
      *> signed receivers: a wrong value or alignment fails the line.
      *> §1985:VI.6.8.4 GR2 - with several identifier-1 the value is
      *> developed ONCE and stored in each: GR2-A stores A + 1 in A and B
      *> (storing in A first and re-evaluating would give B 07); GR2-B and
      *> GR2-C store one value in receivers of different shapes, each
      *> with its own truncation or ROUNDED. WS-C is shown through a
      *> numeric edited MOVE: DISPLAY's own conversion of an implied
      *> decimal point is the implementor's (§1985:VI.6.10.4 GR1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF0202.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A   PIC 99 VALUE 5.
       01  WS-B   PIC 99 VALUE 0.
       01  WS-C   PIC 9V99 VALUE 0.
       01  WS-D   PIC ZZ9.99.
       01  WS-CE  PIC 9.99.
       01  WS-S   PIC 99 VALUE 42.
       01  WS-N   PIC S9(3) SIGN IS LEADING SEPARATE VALUE 0.
       01  WS-B-E PIC Z9.
       01  WS-N-E PIC +999.
       01  WS-A-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE WS-B = WS-S.
           MOVE WS-B TO WS-B-E
           DISPLAY "GR1-A " WS-B-E.
           COMPUTE WS-C = 1.25.
           MOVE WS-C TO WS-CE.
           DISPLAY "GR1-B " WS-CE.
           COMPUTE WS-D = WS-S.
           DISPLAY "GR1-C [" WS-D "]".
           COMPUTE WS-N = -17.
           MOVE WS-N TO WS-N-E
           DISPLAY "GR1-D " WS-N-E.
           COMPUTE WS-A WS-B = WS-A + 1.
           MOVE WS-A TO WS-A-E
           MOVE WS-B TO WS-B-E
           DISPLAY "GR2-A " WS-A-E " " WS-B-E.
           COMPUTE WS-B WS-C WS-D = 10 / 4.
           MOVE WS-C TO WS-CE.
           MOVE WS-B TO WS-B-E
           DISPLAY "GR2-B " WS-B-E " " WS-CE " [" WS-D "]".
           COMPUTE WS-B ROUNDED WS-C = 7 / 2.
           MOVE WS-C TO WS-CE.
           MOVE WS-B TO WS-B-E
           DISPLAY "GR2-C " WS-B-E " " WS-CE.
           EXIT PROGRAM.
       END PROGRAM G85BF0202.
      *>--- test
      *> id: 1985-GR-VI_6_8_4-3
      *> rules: [1985-GR-VI.6.8.4-3]
      *> accept: [85]
      *>---
      *> §1985:VI.6.8.4 GR3 (THE COMPUTE STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. CMPTST.
000300 ENVIRONMENT DIVISION.
000400 DATA DIVISION.
000500 WORKING-STORAGE SECTION.
000600 01  A        PIC 9(10)  VALUE 5.
000700 01  B        PIC V9(10) VALUE .5.
000800 01  R        PIC 9.9.
000900 PROCEDURE DIVISION.
001000 P1.
001100     COMPUTE R = A + B.
001200     DISPLAY R.
001300     EXIT PROGRAM.
       END PROGRAM CMPTST.
