      *>--- conformance-case
      *> id: flag_14_inside_an_environment_clause
      *> rules: [SR-7.3.15.3-1]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: flag_14_between_environment_clauses
      *> source-format: fixed
      *>---
      *> §2023:7.3.15.3 SR1: "The FLAG-14 directive may be specified
      *> only between clauses in divisions other than the procedure
      *> division and only between statements in the procedure
      *> division." The marked one stands inside a CLASS clause of the
      *> environment division. Fails if a directive inside a clause is
      *> looked for in the data division alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G7F14I.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CLASS LOW-DIGIT IS
<<     >>FLAG-14 OFF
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
