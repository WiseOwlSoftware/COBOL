      *>--- conformance-case
      *> id: 2002-SR-8_4_2_2_2-12
      *> rules: [2002-SR-8.4.2.2.2-12, 2014-SR-8.4.2.2.2-14,
      *>    SR-8.4.3.2.3-14]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:8.4.2.2.2 SR12 (§2014:8.4.2.2.2 SR14): "If
      *> function-prototype-name-1 is specified" and the formal
      *> parameter is BY REFERENCE, the subscript of a bit argument
      *> consists of fixed-point numeric literals or an arithmetic
      *> expression of them. ELEM (1 + 1) and ELEM (3) comply, and each
      *> starts at a byte boundary.
      *> INTEGER-OF-BOOLEAN is an intrinsic function and has no
      *> prototype, so its argument may have the data-name I as its
      *> subscript. A compiler that applies the rule to every function
      *> refuses the program.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. TESTBIT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 B PIC 1(8) USAGE BIT.
       01 R PIC 9.
       PROCEDURE DIVISION USING BY REFERENCE B RETURNING R.
           IF B = B"00000001"
               MOVE 1 TO R
           ELSE
               MOVE 0 TO R
           END-IF
           GOBACK.
       END FUNCTION TESTBIT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION TESTBIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 ELEM PIC 1(8) USAGE BIT OCCURS 3 TIMES.
       01 I PIC 9 VALUE 2.
       01 W PIC 9.
       01 WX PIC X.
       PROCEDURE DIVISION.
           MOVE B"00000000" TO ELEM(1)
           MOVE B"00000001" TO ELEM(2)
           MOVE B"00000000" TO ELEM(3)
           COMPUTE W = FUNCTION TESTBIT(ELEM(1 + 1))
           MOVE W TO WX
           DISPLAY "RESULT " WX
           COMPUTE W = FUNCTION TESTBIT(ELEM(3))
           MOVE W TO WX
           DISPLAY "RESULT " WX
           IF FUNCTION INTEGER-OF-BOOLEAN (ELEM (I)) = 1
               DISPLAY "INTRINSIC 1"
           ELSE
               DISPLAY "INTRINSIC WRONG"
           END-IF
           STOP RUN.
       END PROGRAM MAINPROG.
