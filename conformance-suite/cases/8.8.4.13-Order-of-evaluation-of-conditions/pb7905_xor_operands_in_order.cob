      *>--- conformance-case
      *> id: pb7905_xor_operands_in_order
      *> rules: [GR-8.8.4.13-p1, GR-8.8.4.13-1, GR-8.8.4.13-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> kb/Work PB7905 - the operands of XOR are evaluated from left
      *> to right, the functions in them included.
      *> 8.8.4.13 GR1: "The constituent connected conditions within a
      *> hierarchical level are evaluated in order from left to right";
      *> GR2: "Values are established for arithmetic expressions and
      *> functions if and when the conditions containing them are
      *> evaluated."
      *> The function displays its argument, adds 1 to the external
      *> item N and returns the argument. N is 1 before each leg, so a
      *> condition that reads N tells whether the function ran before
      *> it.
      *> EXPECTED OUTPUT, DERIVED (why each leg can fail):
      *>   1 N = 1 is true, the function returns 1: true XOR true is
      *>     false. Running the function first makes N = 1 false, T.
      *>   2 true, then N = 2 read after the function is true: F XOR'd
      *>     from left: N = 1 (T), f1 = 9 (F), N = 2 (T), so F.
      *>   3 N = 9 is false and ends the AND level: no function runs.
      *>   4 the inner XOR level is evaluated in its order: T XOR T.
      *>   5 the sign condition's function runs second.
      *>   6 the class condition's function runs second.
      *>   7 the WHEN phrase is evaluated in its order.
      *>   8 the selection subject itself is an XOR.
      *>   9 PERFORM UNTIL: N = 2 is false, f1 = 2 false; the body does
      *>     not change N; the first test left it 2, so the second test
      *>     is true XOR false and ends with N = 3.
      *>   A SEARCH WHEN: N = 1 XOR f1 = 9 is true at the first element.
      *>   B an IF within an EVALUATE phrase.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB7905F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PB7905F-X PIC 9 EXTERNAL.
       01 W PIC X.
       LINKAGE SECTION.
       01 V PIC 9.
       01 R PIC 9.
       PROCEDURE DIVISION USING V RETURNING R.
           MOVE V TO W
           DISPLAY "f" W " " WITH NO ADVANCING
           ADD 1 TO PB7905F-X
           MOVE V TO R
           GOBACK.
       END FUNCTION PB7905F.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7905XOR.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB7905F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PB7905F-X PIC 9 EXTERNAL.
       01 D PIC X.
       01 T-G VALUE "123".
          05 T PIC 9 OCCURS 3 INDEXED BY IX.
       PROCEDURE DIVISION.
       MAIN.
           MOVE 1 TO PB7905F-X  DISPLAY "1 " WITH NO ADVANCING
           IF PB7905F-X = 1 XOR PB7905F(1) = 1
               DISPLAY "T" ELSE DISPLAY "F" END-IF
           MOVE 1 TO PB7905F-X  DISPLAY "2 " WITH NO ADVANCING
           IF PB7905F-X = 1 XOR PB7905F(1) = 9 XOR PB7905F-X = 2
               DISPLAY "T" ELSE DISPLAY "F" END-IF
           MOVE 1 TO PB7905F-X  DISPLAY "3 " WITH NO ADVANCING
           IF PB7905F-X = 9 AND (PB7905F-X = 1 XOR PB7905F(1) = 1)
               DISPLAY "T" ELSE DISPLAY "F" END-IF
           MOVE 1 TO PB7905F-X  DISPLAY "4 " WITH NO ADVANCING
           IF PB7905F-X < 9 AND (PB7905F-X = 1 XOR PB7905F(1) = 1)
               DISPLAY "T" ELSE DISPLAY "F" END-IF
           MOVE 1 TO PB7905F-X  DISPLAY "5 " WITH NO ADVANCING
           IF PB7905F-X = 1 XOR PB7905F(1) IS POSITIVE
               DISPLAY "T" ELSE DISPLAY "F" END-IF
           MOVE 1 TO PB7905F-X  DISPLAY "6 " WITH NO ADVANCING
           IF PB7905F-X = 1 XOR PB7905F(1) IS NUMERIC
               DISPLAY "T" ELSE DISPLAY "F" END-IF
           MOVE 1 TO PB7905F-X  DISPLAY "7 " WITH NO ADVANCING
           EVALUATE TRUE
             WHEN PB7905F-X = 1 EXCLUSIVE-OR PB7905F(1) = 1
               DISPLAY "T"
             WHEN OTHER DISPLAY "F"
           END-EVALUATE
           MOVE 1 TO PB7905F-X  DISPLAY "8 " WITH NO ADVANCING
           EVALUATE PB7905F-X = 1 XOR PB7905F(1) = 1
             WHEN TRUE DISPLAY "T"
             WHEN FALSE DISPLAY "F"
           END-EVALUATE
           MOVE 1 TO PB7905F-X  DISPLAY "9 " WITH NO ADVANCING
           PERFORM UNTIL PB7905F-X = 2 XOR PB7905F(1) = 2
               CONTINUE
           END-PERFORM
           MOVE PB7905F-X TO D
           DISPLAY "N=" D
           MOVE 1 TO PB7905F-X  DISPLAY "A " WITH NO ADVANCING
           SET IX TO 1
           SEARCH T
             AT END DISPLAY "END"
             WHEN PB7905F-X = 1 XOR PB7905F(1) = 9
               MOVE T(IX) TO D
               DISPLAY "T" D
           END-SEARCH
           MOVE 1 TO PB7905F-X  DISPLAY "B " WITH NO ADVANCING
           EVALUATE PB7905F-X
             WHEN 1
               IF PB7905F-X = 1 XOR PB7905F(1) = 1
                   DISPLAY "T" ELSE DISPLAY "F" END-IF
             WHEN OTHER DISPLAY "OTHER"
           END-EVALUATE
           STOP RUN.
       END PROGRAM PB7905XOR.
