      *>--- conformance-case
      *> id: inspect_characters_by_zero_length_parameter
      *> rules: [2002-GR-14.8.21.3-14, 2014-GR-14.9.21.3-15]
      *> accept: [2002, 2014]
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2002:14.8.21.3 GR14 (§2014:14.9.21.3 GR15): "When the
      *> CHARACTERS phrase is used, the data item referenced by
      *> identifier-5 shall be one character in length. If it is not,
      *> the EC-RANGE-INSPECT-SIZE exception condition is set to
      *> exist".
      *> Identifier-5 is the formal parameter P with the ANY LENGTH
      *> clause: a zero-length item when the argument is one, else as
      *> long as the argument (§2002:13.16.2.3 GR1). G contains only a
      *> variable-occurrence item, so its length is N when it is
      *> passed by content (§2002:14.7.1.1).
      *> N = 1: every character of S is replaced, ****. N = 0: the
      *> length of P is not one, so the declarative runs and resumes
      *> at the next statement. The result of that INSPECT statement
      *> is undefined, so S is not displayed after it.
      *> Fails if only a length greater than one raises the condition,
      *> or if a parameter with the ANY LENGTH clause always does.
       >>TURN EC-RANGE-INSPECT-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSPAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 1.
       01  G.
           05  T PIC X OCCURS 0 TO 5 DEPENDING ON N.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "*" TO T (1)
           CALL "INSPALS" AS NESTED USING BY CONTENT G
           MOVE 0 TO N
           CALL "INSPALS" AS NESTED USING BY CONTENT G
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSPALS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S PIC X(4) VALUE "ABCD".
       01  L PIC 9.
       LINKAGE SECTION.
       01  P PIC X ANY LENGTH.
       PROCEDURE DIVISION USING P.
       DECLARATIVES.
       SIZE-S SECTION.
           USE AFTER EXCEPTION CONDITION EC-RANGE-INSPECT-SIZE.
       SIZE-P.
           DISPLAY FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           INSPECT S REPLACING CHARACTERS BY P
           MOVE FUNCTION LENGTH (P) TO L
           IF L = 1
               DISPLAY S
           ELSE
               DISPLAY "END"
           END-IF
           GOBACK.
       END PROGRAM INSPALS.
       END PROGRAM INSPAL.
