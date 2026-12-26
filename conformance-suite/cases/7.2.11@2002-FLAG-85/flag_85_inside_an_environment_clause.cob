      *>--- conformance-case
      *> id: flag_85_inside_an_environment_clause
      *> rules: [2002-SR-7.2.11.2-1, 2014-SR-7.3.12.2-1]
      *> flag: {kind: syntax, at: [2002, 2014]}
      *> control: flag_85_between_environment_clauses
      *> source-format: fixed
      *>---
      *> §2002:7.2.11.2 SR1 (§2014:7.3.12.2 SR1): "The FLAG-85
      *> directive may be specified only between clauses in divisions
      *> other than the procedure division and only between statements
      *> in the procedure division." The marked one stands inside a
      *> CLASS clause of the environment division. Fails if a
      *> directive inside a clause is looked for in the data division
      *> alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G7F85I.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CLASS LOW-DIGIT IS
<<     >>FLAG-85 ALL OFF
               "1" THRU "3"
           CLASS HIGH-DIGIT IS
               "7" THRU "9".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X VALUE "2".
       01  B PIC X VALUE "8".
       PROCEDURE DIVISION.
       MAIN-P.
           IF A IS LOW-DIGIT AND A IS NOT HIGH-DIGIT
               DISPLAY "2 IS LOW"
           END-IF
           IF B IS HIGH-DIGIT AND B IS NOT LOW-DIGIT
               DISPLAY "8 IS HIGH"
           END-IF
           STOP RUN.
