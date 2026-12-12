      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5108_function_placement_85_legal
      *> rules: [GR-15.2-1, GR-15.2-4]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> kb/Work PB5108 - the control of pb5108-numeric-function-as-
      *> identifier-85: what X3.23-1985 Amendment 1 still admits. A
      *> numeric or integer function is legal "in an arithmetic
      *> expression" (IV 4.3.8.3.3 SR4), COMPUTE's right side and a
      *> relation's operands among them, and an ALPHANUMERIC function
      *> "anywhere in the general formats that an identifier is
      *> permitted" (SR3), so MOVE takes UPPER-CASE.
      *> DERIVATION (W = "abcd", N = 0): COMPUTE N = SQRT (4) + LENGTH (W)
      *> = 2 + 4 = 6; MAX (N 9) = 9 > N = 6 is true, so the IF branch
      *> shows T; UPPER-CASE (W) = "ABCD" is moved to U and displayed.
      *> (DISPLAY shows only alphanumeric items: the portability lint.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5108L.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N                   PIC 9(3) VALUE 0.
       01  W                   PIC X(4) VALUE "abcd".
       01  U                   PIC X(4).
       01  E                   PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE N = FUNCTION SQRT (4) + FUNCTION LENGTH (W).
           MOVE N TO E.
           DISPLAY "N " E.
           IF FUNCTION MAX (N 9) > N
               DISPLAY "T"
           ELSE
               DISPLAY "F"
           END-IF.
           MOVE FUNCTION UPPER-CASE (W) TO U.
           DISPLAY U.
           EXIT PROGRAM.
       END PROGRAM PB5108L.
      *>--- test
      *> id: pb5108-numeric-function-as-identifier-85
      *> rules: [GR-15.2-4, GR-15.2-5]
      *>---
      *> kb/Work PB5108 - X3.23-1985 Amendment 1: "A function-identifier
      *> which references an integer or numeric function may be used only
      *> in an arithmetic expression" (IV 4.3.8.3.3 SR4; 1989 A.2.3 GR2
      *> and GR3). MOVE's sending operand is identifier-1 or literal-1
      *> (VI 6.15.2), so at 85 the numeric function SQRT written there is
      *> refused with COBOL0900 (construct numeric-function-identifier-
      *> operand-2002); from 2002 it is a numeric sender (2002 Annex F.2
      *> item 60), pb5108_numeric_function_as_identifier. The control, an
      *> ALPHANUMERIC function in the same position, stays legal at 85
      *> (SR3) and is pb5108_function_placement_85_legal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5108N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N                   PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION SQRT (4) TO N.
           STOP RUN.
      *>--- test
      *> id: pb5108_numeric_function_as_identifier
      *> rules: [GR-15.2-4, GR-15.2-5]
      *> accept: [2002, 2014, 2023]
      *>---
      *> kb/Work PB5108 - from ISO/IEC 1989:2002 a numeric or integer
      *> function is used wherever a numeric sender is allowed: 15.2 says
      *> a function "may be used anywhere a sending data item of that
      *> class and category may be specified", and 2002 Annex F.2 item 60
      *> removed X3.23-1985 Amendment 1's "may be used only in an
      *> arithmetic expression" (IV 4.3.8.3.3 SR4). The 1985 refusal is
      *> pb5108-numeric-function-as-identifier-85; the construct is
      *> numeric-function-identifier-operand-2002.
      *> DERIVATION (N = 7 and Y = 10 at the start, W = "ABCD"):
      *> MOVE SQRT (4) TO N gives N = 2 (15.4.1: the square root, 2);
      *> ADD LENGTH (W) TO Y gives 10 + 4 = 14; SUBTRACT SQRT (4) FROM Y
      *> gives 12; MULTIPLY MAX (N 3) BY Y gives 3 * 12 = 36; DIVIDE
      *> MAX (N 3) INTO Y gives 36 / 3 = 12; PERFORM INTEGER (2.5) TIMES
      *> runs the greatest integer not greater than 2.5, 2 times; the
      *> VARYING loop starts K at LENGTH (W) = 4 and stops once K > 5, so
      *> it runs for K = 4 and K = 5. Each statement's operand is an
      *> identifier position, so each is the case 85 refuses.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5108P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N                   PIC 9(3) VALUE 7.
       01  Y                   PIC 9(3) VALUE 10.
       01  K                   PIC 9(3).
       01  C                   PIC 9(3) VALUE 0.
       01  W                   PIC X(4) VALUE "ABCD".
       01  E                   PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION SQRT (4) TO N.
           MOVE N TO E.
           DISPLAY "N " E.
           ADD FUNCTION LENGTH (W) TO Y.
           MOVE Y TO E.
           DISPLAY "ADD " E.
           SUBTRACT FUNCTION SQRT (4) FROM Y.
           MOVE Y TO E.
           DISPLAY "SUB " E.
           MULTIPLY FUNCTION MAX (N 3) BY Y.
           MOVE Y TO E.
           DISPLAY "MUL " E.
           DIVIDE FUNCTION MAX (N 3) INTO Y.
           MOVE Y TO E.
           DISPLAY "DIV " E.
           PERFORM FUNCTION INTEGER (2.5) TIMES
               ADD 1 TO C
           END-PERFORM.
           MOVE C TO E.
           DISPLAY "TIMES " E.
           MOVE 0 TO C.
           PERFORM VARYING K FROM FUNCTION LENGTH (W) BY 1
               UNTIL K > 5
               ADD 1 TO C
           END-PERFORM.
           MOVE C TO E.
           DISPLAY "VARY " E.
           GOBACK.
       END PROGRAM PB5108P.
