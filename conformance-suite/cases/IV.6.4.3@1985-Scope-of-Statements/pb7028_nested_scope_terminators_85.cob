      *>--- conformance-case
      *> id: pb7028_nested_scope_terminators_85
      *> rules: [1985-GR-IV.6.4.3-p4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> kb/Work PB7028: §1985:IV.6.4.3 p4 (cite.py: OK): "When a
      *> delimited scope statement is nested within another delimited
      *> scope statement with the same verb, each explicit scope
      *> terminator terminates the statement begun by the most recently
      *> preceding, and as yet unterminated, occurrence of that verb."
      *> The program nests PERFORM ... END-PERFORM in PERFORM ...
      *> END-PERFORM and IF ... END-IF in IF ... END-IF.
      *> Derivation: N starts 0. The outer PERFORM runs 2 times; each run
      *> the inner PERFORM adds 1 three times and its END-PERFORM ends
      *> only the inner one, so the statement ADD 10 that follows is
      *> inside the outer: 2 * (3 + 10) = 26.
      *> The IF block runs for (X, Y) = (1, 3), (2, 2) and (1, 2). The
      *> first END-IF ends the inner IF, so DISPLAY "X1" belongs to the
      *> outer IF: (1, 3) shows "X1" only (the inner is false); (2, 2)
      *> shows nothing (the outer is false, so neither the inner IF nor
      *> "X1" runs); (1, 2) shows "Y2" then "X1". Each run ends with
      *> "END".
      *> How it can fail: a compiler whose first END-IF ends the outer
      *> statement shows "X1" for (2, 2) or nothing after "Y2".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7028SCP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N      PIC 99 VALUE 0.
       01  N-E    PIC Z9.
       01  X      PIC 9.
       01  Y      PIC 9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM 2 TIMES
               PERFORM 3 TIMES
                   ADD 1 TO N
               END-PERFORM
               ADD 10 TO N
           END-PERFORM.
           MOVE N TO N-E.
           DISPLAY "N " N-E.
           MOVE 1 TO X.
           MOVE 3 TO Y.
           PERFORM SHOW.
           MOVE 2 TO X.
           MOVE 2 TO Y.
           PERFORM SHOW.
           MOVE 1 TO X.
           MOVE 2 TO Y.
           PERFORM SHOW.
           STOP RUN.
       SHOW.
           IF X = 1
               IF Y = 2
                   DISPLAY "Y2"
               END-IF
               DISPLAY "X1"
           END-IF.
           DISPLAY "END".
