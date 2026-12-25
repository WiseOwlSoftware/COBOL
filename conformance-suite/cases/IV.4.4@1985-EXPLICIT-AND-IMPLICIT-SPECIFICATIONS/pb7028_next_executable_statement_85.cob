      *>--- conformance-case
      *> id: pb7028_next_executable_statement_85
      *> rules: [1985-GR-IV.4.4.2-1, 1985-GR-IV.4.4.2-p5, 1985-GR-IV.4.4.2-p7, 1985-GR-IV.4.4.2-L2.3, 1985-GR-IV.4.4.2-L2.4,
      *>    1985-SR-IV.6.4.1.4.2-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> kb/Work PB7028: implicit transfers of control. §1985:IV.4.4.2
      *> GR1 (cite.py: OK): "If a paragraph is being executed under
      *> control of another COBOL statement (for example, PERFORM ...) and
      *> the paragraph is the last paragraph in the range of the
      *> controlling statement, then an implied transfer of control occurs
      *> from the last statement in the paragraph to the control mechanism
      *> of the last executed controlling statement", and, for iterative
      *> execution, an implicit transfer to the first statement of the
      *> first paragraph in the range for each iteration.
      *> §1985:IV.4.4.2 p5 (cite.py: OK): "the term 'next executable
      *> statement' is used to refer to the next COBOL statement to which
      *> control is transferred". §1985:IV.4.4.2 p7 (cite.py: OK): when
      *> there is no next executable statement and "the program execution
      *> is in the nondeclarative procedures portion of a program under
      *> control of a CALL statement, ... an implicit EXIT PROGRAM
      *> statement is executed". §1985:IV.4.4.2 GRL2.3 (cite.py: OK) names
      *> "The last statement in a program when the paragraph in which it
      *> appears is not being executed under the control of some other
      *> COBOL statement in that program" as such a case, and GRL2.4
      *> (cite.py: OK) "A STOP RUN statement or EXIT PROGRAM statement
      *> that transfers control outside the COBOL program."
      *> Derivation: P1 performs A THRU B: A shows "A", B (the last
      *> paragraph of the range) shows "B" and control returns after the
      *> PERFORM (GR1): "AFTER". PERFORM C 2 TIMES executes the one
      *> paragraph twice, each time returning to the control mechanism:
      *> "C" "C". PERFORM A THRU B 2 TIMES transfers from the end of B to
      *> the first paragraph of the range for the second iteration: "A"
      *> "B" "A" "B", then "AFTER TWO". A, B and C now have had more than
      *> one controlling statement, and the return is to "the last
      *> executed controlling statement" (GR1): the second PERFORM of C
      *> goes on with "AFTER C", and the PERFORM of C in E, itself
      *> performed, goes on in E: "C" "E", then "AFTER E".
      *> CALL of PB7028SUB runs its last statement, a DISPLAY of
      *> "SUB", which is the last statement of a called program under no
      *> controlling statement, so the implicit EXIT PROGRAM returns to
      *> the caller (p7): "BACK". STOP RUN ends the run unit (GRL2.4).
      *> How it can fail: a compiler that falls through into the next
      *> paragraph after the range, performs C once, iterates only the
      *> last paragraph of a range, keeps the return of the first
      *> statement that controlled a paragraph, or does not return
      *> from the called program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7028MAIN.
       PROCEDURE DIVISION.
       P1.
           PERFORM A THRU B.
           DISPLAY "AFTER".
           PERFORM C 2 TIMES.
           PERFORM A THRU B 2 TIMES.
           DISPLAY "AFTER TWO".
           PERFORM C.
           DISPLAY "AFTER C".
           PERFORM E.
           DISPLAY "AFTER E".
           CALL "PB7028SUB".
           DISPLAY "BACK".
           STOP RUN.
       A.
           DISPLAY "A".
       B.
           DISPLAY "B".
       C.
           DISPLAY "C".
       E.
           PERFORM C.
           DISPLAY "E".
       END PROGRAM PB7028MAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7028SUB.
       PROCEDURE DIVISION.
       S1.
           DISPLAY "SUB".
       END PROGRAM PB7028SUB.
