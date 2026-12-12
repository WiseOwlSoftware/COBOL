      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb6019_argument_breach_85
      *> rules: [1989-AR-A.2.14.3-1, 1989-AR-A.2.40.3-2]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB6019 - at COBOL-85 an intrinsic argument whose
      *> value breaks its function's argument rules terminates the
      *> run unit, the same path an integer argument that is not an
      *> integer takes (pb5889_run_time_check_85).
      *>
      *> §1989:A.2.14.3 AR1 (cite.py --check): "Argument-1 must be
      *> an integer greater than or equal to zero." N - 5 is -4.
      *> §1989:A.2.2 p5: if the arguments do not comply with their
      *> constraints "the result of the reference to the
      *> function-identifier is undefined" (as Amendment 2 corrects
      *> it, kb/Work PB5045), and the Correction Amendment's clarification
      *> "allows an implementation of amended third Standard COBOL
      *> to terminate processing" (§1993:p.B-46). The run unit is
      *> terminated with a message naming the function and the
      *> value, never continued with a made-up 0.
      *> EXPECTED: SQRT (4) is 2 (§1989:A.2.40.4 RV1 "the absolute
      *> value of the approximation of the square root"), shown as
      *> SQRT 2; BEFORE is shown; the FACTORIAL reference ends the
      *> run, so AFTER is never shown.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6019F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N  PIC S9 VALUE 1.
       01  Q  PIC 9 VALUE 4.
       01  S  PIC 9.
       01  R  PIC 9(4).
       01  S-E PIC X.
       01  R-E PIC ZZZ9.
       PROCEDURE DIVISION.
       P1.
           COMPUTE S = FUNCTION SQRT (Q).
           MOVE S TO S-E
           DISPLAY "SQRT " S-E.
           DISPLAY "BEFORE".
           COMPUTE R = FUNCTION FACTORIAL (N - 5).
           MOVE R TO R-E
           DISPLAY "AFTER " R-E.
           EXIT PROGRAM.
       END PROGRAM PB6019F.
      *>--- test
      *> id: g85_f36_01
      *> rules: [1989-AR-A.2.14.3-1, 1989-FMT-A.2.14.2, 1989-RV-A.2.14.4-1, 1989-RV-A.2.14.4-2]
      *> accept: [85]
      *>---
      *> §1989:A.2.14.3 AR1 - argument-1 an integer >= 0: zero, a
      *> literal, a data item and an integer arithmetic expression
      *> (§1989:A.2.2 AR4) are each accepted and evaluated.
      *> §1989:A.2.14.4 RV1 - zero returns 1 (line 1).
      *> §1989:A.2.14.4 RV2 - a positive argument returns its
      *> factorial: 1!=1, 5!=120, 10!=3628800, (10-7)!=6 (lines 2-5).
      *> A leg fails if 0! is not 1, if a data-item or expression
      *> argument is refused, or if any factorial is wrong.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F3601.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N  PIC 99 VALUE 10.
       01  R  PIC 9(7).
       01  R-E PIC ZZZZZZ9.
       PROCEDURE DIVISION.
       P1.
           COMPUTE R = FUNCTION FACTORIAL (0).
           MOVE R TO R-E
           DISPLAY R-E.
           COMPUTE R = FUNCTION FACTORIAL (1).
           MOVE R TO R-E
           DISPLAY R-E.
           COMPUTE R = FUNCTION FACTORIAL (5).
           MOVE R TO R-E
           DISPLAY R-E.
           COMPUTE R = FUNCTION FACTORIAL (N).
           MOVE R TO R-E
           DISPLAY R-E.
           COMPUTE R = FUNCTION FACTORIAL (N - 7).
           MOVE R TO R-E
           DISPLAY R-E.
           EXIT PROGRAM.
       END PROGRAM G85F3601.
      *>--- test
      *> id: g85_f35_04
      *> rules: [1989-FMT-A.2.14.2]
      *> accept: [85]
      *>---
      *> §1989:A.2.14.2 - the general format "FUNCTION FACTORIAL
      *> ( argument-1 )": one parenthesised integer argument, given as a
      *> literal, an integer data item and an always-integral arithmetic
      *> expression (§1989:A.2.2 AR4). §1989:A.2.3 GR3 confines an
      *> integer function to an arithmetic expression, hence COMPUTE.
      *> Values: §1989:A.2.14.4 RV1 "If the value of argument-1 is
      *> zero, the value 1 is returned." and RV2 "If the value of
      *> argument-1 is positive, its factorial is returned.":
      *>   FACTORIAL (0)        = 1
      *>   FACTORIAL (1)        = 1
      *>   FACTORIAL (W-I = 5)  = 120
      *>   FACTORIAL (W-I + 5)  = 10! = 3628800
      *> Each leg fails if the format is refused at 85 or a value is
      *> wrong.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F3504.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-I      PIC 9(2) VALUE 5.
       01  W-F      PIC 9(7).
       01  W-F-E PIC ZZZZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE W-F = FUNCTION FACTORIAL (0).
           MOVE W-F TO W-F-E
           DISPLAY "F0=" W-F-E.
           COMPUTE W-F = FUNCTION FACTORIAL (1).
           MOVE W-F TO W-F-E
           DISPLAY "F1=" W-F-E.
           COMPUTE W-F = FUNCTION FACTORIAL (W-I).
           MOVE W-F TO W-F-E
           DISPLAY "F5=" W-F-E.
           COMPUTE W-F = FUNCTION FACTORIAL (W-I + 5).
           MOVE W-F TO W-F-E
           DISPLAY "F10=" W-F-E.
           EXIT PROGRAM.
       END PROGRAM G85F3504.
      *>--- test
      *> id: 1989-GR-A_2_14_1-p1
      *> rules: [1989-GR-A.2.14.1-p1]
      *> accept: [85]
      *>---
      *> §1989:A.2.14.1 p1 (THE FACTORIAL FUNCTION). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-20.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      *> s-20 probe factorial-85: FACTORIAL value; type integer (accepted where an integer argument is required)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PFACTOR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC S9(8)V9(6).
       01 I PIC S9(9).
       01 N PIC S9(9).
       01 X PIC X(30).
       01 A1 PIC A(3) VALUE "ABC".
       01 A2 PIC A(3) VALUE "ABD".
       01 OK PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       P0.
           COMPUTE I = FUNCTION FACTORIAL(0).
           IF I = 1
               DISPLAY "OK   FACTORIAL value 1"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL FACTORIAL value 1"
           END-IF.
           COMPUTE I = FUNCTION FACTORIAL(5).
           IF I = 120
               DISPLAY "OK   FACTORIAL value 2"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL FACTORIAL value 2"
           END-IF.
           COMPUTE I = FUNCTION MOD(FUNCTION FACTORIAL(5) 7).
           IF I = 1
               DISPLAY "OK   FACTORIAL is an integer operand"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL FACTORIAL is an integer operand"
           END-IF.
           IF OK = 1 DISPLAY "PASS" ELSE DISPLAY "FAIL".
           EXIT PROGRAM.
       END PROGRAM PFACTOR.
