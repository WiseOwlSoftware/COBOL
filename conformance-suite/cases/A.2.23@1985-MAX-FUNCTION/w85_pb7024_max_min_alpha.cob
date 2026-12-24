      *>--- conformance-case
      *> id: w85_pb7024_max_min_alpha
      *> rules: [1989-GR-A.2.23.1-T1.1, 1989-GR-A.2.23.1-T1.2,
      *>    1989-GR-A.2.27.1-T1.1, 1989-GR-A.2.27.1-T1.2,
      *>    1989-GR-A.2.27.1-p1, 1989-GR-A.2.4-p6, 1989-AR-A.2.2-2,
      *>    2014-RV-15.6-T22.49, 2014-RV-15.6-T22.53, RV-15.63.4-3,
      *>    1989-RV-A.2.27.4-3, 2002-RV-15.51.3-3, 2014-RV-15.59.3-3]
      *> accept: {from: 85}
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> §2023:15.63.4 RV3: "If the type of the function is alphanumeric or
      *> national, the size of the returned value is the same as the size of
      *> the selected argument-1." MIN (X1 X2) selects "A-1", so its length
      *> is 3 and not X2's 5; MIN (AL1 "PEAR") selects "APPLE", length 5.
      *> The MAX and MIN functions' table rows 1 and 2 (rows
      *> 1989-GR-A.2.23.1-T1.1, -T1.2, 1989-GR-A.2.27.1-T1.1, -T1.2):
      *> MAX and MIN of alphabetic, and of alphanumeric,
      *> arguments are alphanumeric functions; §1989:A.2.4 p6 "A
      *> function that has only alphabetic arguments is type
      *> alphanumeric"; §1989:A.2.27.1 p1 MIN "returns the content of
      *> the argument-1 that contains the minimum value"; §1989:A.2.2
      *> AR2: an alphabetic argument is an alphabetic item or a
      *> nonnumeric literal of alphabetic characters only, and "The
      *> size associated with the argument can be used". The size of
      *> the result is the selected argument's (§1989:A.2.23.4 RV3).
      *> kb/Work PB7024: the portable form of 1989-GR-A_2_23_1-T1_1,
      *> -T1_2, 1989-GR-A_2_27_1-T1_1, -T1_2 and g85_bf04_07. The
      *> arguments compare "according to the rules for simple
      *> conditions" (§1989:A.2.23.4 RV1), so the program names
      *> STANDARD-1 as its collating sequence (§1985:VI.4.5.4 GR4a,
      *> X3.4-1977: A < B < ... < Z, 1 < 2, space below both).
      *> The type is shown by a class test legal only on an
      *> alphanumeric function: "If identifier-1 is a
      *> function-identifier, it must reference an alphanumeric
      *> function" (§1985:VI.6.3.1.2 p3), and "The NUMERIC test cannot
      *> be used with an item whose data description describes the
      *> item as alphabetic" (§1985:VI.6.3.1.2 p5). ABD and ABC are
      *> not numeric under any sequence, so each test is false.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85MAXAL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N   PIC S9(9).
       01 X   PIC X(30).
       01 A1  PIC A(3) VALUE "ABC".
       01 A2  PIC A(3) VALUE "ABD".
       01 AL1 PIC A(5) VALUE "APPLE".
       01 X1  PIC X(3) VALUE "A-1".
       01 X2  PIC X(5) VALUE "A-2XY".
       01 OK  PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       P0.
           MOVE FUNCTION MAX (A1 A2) TO X.
           IF X = "ABD"
               DISPLAY "OK   MAX of alphabetic items"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL MAX of alphabetic items"
           END-IF.
           MOVE FUNCTION MIN (A1 A2) TO X.
           IF X = "ABC"
               DISPLAY "OK   MIN of alphabetic items"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL MIN of alphabetic items"
           END-IF.
           MOVE SPACES TO X.
           MOVE FUNCTION MIN (A1 A2) TO X (1:3).
           MOVE FUNCTION MAX (A1 A2) TO X (4:3).
           IF X (1:6) = "ABCABD"
               DISPLAY "OK   alphabetic arguments, alphanumeric type"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL alphabetic arguments, alphanumeric type"
           END-IF.
           IF FUNCTION MAX (A1 A2) IS NUMERIC
               MOVE 0 TO OK
               DISPLAY "FAIL MAX of alphabetic items is alphanumeric"
           ELSE
               DISPLAY "OK   MAX of alphabetic items is alphanumeric"
           END-IF.
           IF FUNCTION MIN (A1 A2) IS NUMERIC
               MOVE 0 TO OK
               DISPLAY "FAIL MIN of alphabetic items is alphanumeric"
           ELSE
               DISPLAY "OK   MIN of alphabetic items is alphanumeric"
           END-IF.
           MOVE FUNCTION MAX (AL1 "PEAR") TO X.
           COMPUTE N = FUNCTION LENGTH (FUNCTION MAX (AL1 "PEAR")).
           IF X = "PEAR" AND N = 4
               DISPLAY "OK   alphabetic literal, its size"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL alphabetic literal, its size"
           END-IF.
           COMPUTE N = FUNCTION LENGTH (FUNCTION MIN (AL1 "PEAR")).
           IF N = 5
               DISPLAY "OK   MIN size of the selected argument"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL MIN size of the selected argument"
           END-IF.
           MOVE FUNCTION MAX (X1 X2) TO X.
           COMPUTE N = FUNCTION LENGTH (FUNCTION MAX (X1 X2)).
           IF X = "A-2XY" AND N = 5
               DISPLAY "OK   MAX of alphanumeric items"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL MAX of alphanumeric items"
           END-IF.
           MOVE FUNCTION MIN (X1 X2) TO X.
           COMPUTE N = FUNCTION LENGTH (FUNCTION MIN (X1 X2)).
           IF X = "A-1" AND N = 3
               DISPLAY "OK   MIN of alphanumeric items"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL MIN of alphanumeric items"
           END-IF.
           MOVE SPACES TO X.
           MOVE FUNCTION MIN (X2 X1) TO X (2:3).
           IF X (1:4) = " A-1"
               DISPLAY "OK   MIN is an alphanumeric sending item"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL MIN is an alphanumeric sending item"
           END-IF.
           IF OK = 1 DISPLAY "PASS" ELSE DISPLAY "FAIL".
           STOP RUN.
