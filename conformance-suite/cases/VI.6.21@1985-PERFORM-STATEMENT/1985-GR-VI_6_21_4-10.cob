      *>--- conformance-case
      *> id: 1985-GR-VI_6_21_4-10
      *> rules: [1985-GR-VI.6.21.4-10, 1985-FMT-VI.6.21.2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.21.4 GR10 (THE PERFORM STATEMENT). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the confirmation pass (the redraft of a
      *> WEAK or WRONG record, whose filed defect was fixed; re-run to
      *> MATCH with its expectation unchanged, witnesses-85g) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> D7: condition-1 is true when the PERFORM statement is entered:
      *> SHOW-IJ is not executed. "At the termination of the PERFORM
      *> statement, the data item referenced by identifier-5 contains
      *> literal-3", 2, and identifier-2 "contains literal-1", 5. Fails
      *> if the AFTER item is first set inside the outer loop: J keeps 7.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PERF10.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N    PIC S9 VALUE 3.
       01  C    PIC 99 VALUE 0.
       01  I    PIC 9  VALUE 0.
       01  J    PIC 9  VALUE 0.
       01  C-E PIC Z9.
       01  I-E PIC X.
       01  J-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM BUMP-PARA.
           MOVE C TO C-E
           DISPLAY "A " C-E.
           MOVE 0 TO C.
           PERFORM BUMP-N-PARA N TIMES.
           MOVE C TO C-E
           DISPLAY "B " C-E.
           MOVE 0 TO C.
           MOVE 0 TO N.
           PERFORM BUMP-PARA N TIMES.
           MOVE -2 TO N.
           PERFORM BUMP-PARA N TIMES.
           MOVE C TO C-E
           DISPLAY "B0 " C-E.
           PERFORM BUMP-PARA 2 TIMES.
           MOVE C TO C-E
           DISPLAY "B2 " C-E.
           PERFORM BUMP-PARA UNTIL C > 4.
           MOVE C TO C-E
           DISPLAY "C1 " C-E.
           PERFORM BUMP-PARA UNTIL C > 4.
           MOVE C TO C-E
           DISPLAY "C2 " C-E.
           PERFORM BUMP-PARA WITH TEST AFTER UNTIL C > 4.
           MOVE C TO C-E
           DISPLAY "C3 " C-E.
           PERFORM SHOW-I VARYING I FROM 1 BY 2 UNTIL I > 5.
           MOVE I TO I-E
           DISPLAY "D1 END " I-E.
           PERFORM SHOW-I VARYING I FROM 4 BY 1 UNTIL I > 3.
           MOVE I TO I-E
           DISPLAY "D2 END " I-E.
           PERFORM SHOW-I WITH TEST AFTER
               VARYING I FROM 4 BY 1 UNTIL I > 3.
           MOVE I TO I-E
           DISPLAY "D3 END " I-E.
           PERFORM SKIP-I VARYING I FROM 1 BY 1 UNTIL I > 5.
           MOVE I TO I-E
           DISPLAY "D4 END " I-E.
           PERFORM SHOW-IJ
               VARYING I FROM 1 BY 1 UNTIL I > 2
               AFTER J FROM I BY 1 UNTIL J > 2.
           MOVE I TO I-E
           MOVE J TO J-E
           DISPLAY "D5 END " I-E " " J-E.
           PERFORM SHOW-IJ WITH TEST AFTER
               VARYING I FROM 1 BY 1 UNTIL I = 2
               AFTER J FROM 1 BY 1 UNTIL J = 2.
           MOVE I TO I-E
           MOVE J TO J-E
           DISPLAY "D6 END " I-E " " J-E.
           MOVE 7 TO J.
           PERFORM SHOW-IJ
               VARYING I FROM 5 BY 1 UNTIL I > 3
               AFTER J FROM 2 BY 1 UNTIL J > 9.
           MOVE I TO I-E.
           MOVE J TO J-E.
           DISPLAY "D7 END " I-E " " J-E.
           STOP RUN.
       BUMP-PARA.
           ADD 1 TO C.
       BUMP-N-PARA.
           ADD 1 TO C.
           MOVE 5 TO N.
       SHOW-I.
           MOVE I TO I-E
           DISPLAY "I=" I-E.
       SKIP-I.
           MOVE I TO I-E
           DISPLAY "S=" I-E.
           IF I = 2 MOVE 4 TO I.
       SHOW-IJ.
           MOVE I TO I-E
           MOVE J TO J-E
           DISPLAY "I=" I-E " J=" J-E.
