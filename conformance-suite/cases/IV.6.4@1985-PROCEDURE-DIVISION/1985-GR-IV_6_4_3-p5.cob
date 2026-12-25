      *>--- conformance-case
      *> id: 1985-GR-IV_6_4_3-p5
      *> rules: [1985-GR-IV.6.4.3-p5]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:IV.6.4.3 p5: "When statements are nested within other
      *> statements which allow optional conditional phrases, any
      *> optional conditional phrase encountered is considered to be
      *> the next phrase of the nearest preceding unterminated
      *> statement with which that phrase is permitted to be
      *> associated according to the general format and the syntax
      *> rules for that statement, but with which no such phrase has
      *> already been associated."
      *> An ADD with an ON SIZE ERROR phrase is nested in an IF,
      *> which is nested in an IF, none closed by a scope terminator:
      *>     IF C1 IF C2 ADD 1 TO A
      *>         ON SIZE ERROR DISPLAY "E"
      *>         NOT ON SIZE ERROR DISPLAY "N"
      *>       ELSE DISPLAY "INNER-ELSE"
      *>     ELSE DISPLAY "OUTER-ELSE".
      *> The NOT ON SIZE ERROR phrase is the ADD's, the first ELSE is
      *> the inner IF's (the nearest unterminated statement it may be
      *> associated with: an ADD has no ELSE) and the second ELSE is
      *> the outer IF's (the inner IF already has an ELSE). The four
      *> runs below bind each phrase once:
      *>   C1 true, C2 true, A = 9 (adding 1 overflows PIC 9): E
      *>   C1 true, C2 true, A = 0 (no overflow): N
      *>   C1 true, C2 false: INNER-ELSE
      *>   C1 false: OUTER-ELSE
      *> A binding of the ELSE to the outer IF in the third run, or of
      *> either ELSE to the ADD, changes a line.
      *> "An unterminated statement is one which has not been
      *> previously terminated either explicitly or implicitly": in
      *> AFTER-END the inner IF has no ELSE, and END-IF has ended it, so
      *> the ELSE is the outer IF's. C1 is false: AFTER END-IF. Given to
      *> the inner IF, the ELSE would print nothing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85P5NEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A  PIC 9.
       01  C1 PIC X.
       01  C2 PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "Y" TO C1.
           MOVE "Y" TO C2.
           MOVE 9 TO A.
           PERFORM TRY-IT.
           MOVE 0 TO A.
           PERFORM TRY-IT.
           MOVE "N" TO C2.
           PERFORM TRY-IT.
           MOVE "N" TO C1.
           PERFORM TRY-IT.
           MOVE "Y" TO C2.
           PERFORM AFTER-END.
           STOP RUN.
       TRY-IT.
           IF C1 = "Y" IF C2 = "Y" ADD 1 TO A
               ON SIZE ERROR DISPLAY "E"
               NOT ON SIZE ERROR DISPLAY "N"
               ELSE DISPLAY "INNER-ELSE"
           ELSE DISPLAY "OUTER-ELSE".
       AFTER-END.
           IF C1 = "Y"
               IF C2 = "Y" DISPLAY "WRONG" END-IF
           ELSE DISPLAY "AFTER END-IF".
