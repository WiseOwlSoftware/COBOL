      *>--- conformance-case
      *> id: flag_85_between_environment_clauses
      *> rules: [2002-SR-7.2.11.2-1, 2014-SR-7.3.12.2-1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:7.2.11.2 SR1 (§2014:7.3.12.2 SR1): "The FLAG-85
      *> directive may be specified only between clauses in divisions
      *> other than the procedure division and only between statements
      *> in the procedure division." The directive stands between two
      *> clauses of the SPECIAL-NAMES paragraph, in the environment
      *> division. The two classes hold what their clauses say. Fails
      *> if the directive is accepted between clauses of the data
      *> division alone, or if one of the clauses beside it is lost.
      *> The control of flag_85_inside_an_environment_clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G7F85C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CLASS LOW-DIGIT IS
               "1" THRU "3"
<<     >>FLAG-85 ALL OFF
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
