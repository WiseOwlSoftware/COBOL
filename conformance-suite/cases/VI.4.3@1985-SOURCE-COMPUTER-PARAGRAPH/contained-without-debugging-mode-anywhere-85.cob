      *>--- conformance-case
      *> id: contained-without-debugging-mode-anywhere-85
      *> rules: [1985-GR-VI.4.3.4-5]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.4.3.4 GR5: "If the WITH DEBUGGING MODE clause is not
      *> specified in a program and the program is not contained within
      *> a program including a WITH DEBUGGING MODE clause, any debugging
      *> lines are compiled as if they were comment lines."
      *> DBGNONEI is contained in DBGNONE, whose SOURCE-COMPUTER
      *> paragraph does not have the clause: the debugging line of
      *> DBGNONEI is a comment line.
      *> Fails (INNER-DEBUG) if a contained program compiles its
      *> debugging lines without a look at the clauses of the program
      *> that contains it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGNONE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER.
       OBJECT-COMPUTER. SUITE-COMPUTER.
       PROCEDURE DIVISION.
       OUTER-PARA.
           DISPLAY "OUTER".
           CALL "DBGNONEI".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGNONEI.
       PROCEDURE DIVISION.
       INNER-PARA.
      D    DISPLAY "INNER-DEBUG".
           DISPLAY "INNER".
           EXIT PROGRAM.
       END PROGRAM DBGNONEI.
       END PROGRAM DBGNONE.
