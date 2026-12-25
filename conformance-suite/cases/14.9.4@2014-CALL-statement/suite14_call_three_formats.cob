      *>--- conformance-case
      *> id: suite14_call_three_formats
      *> rules: [2002-FMT-14.8.4.1, 2014-FMT-14.9.4.1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> BY and ON are optional words of the formats: BY is left out
      *> before REFERENCE, CONTENT and VALUE in calls 1 and 3 and written
      *> before REFERENCE and CONTENT in call 3; ON is left out before
      *> OVERFLOW, before EXCEPTION and after NOT.
      *> §2014:14.9.4.1 and §2002:14.8.4.1, the three general formats
      *> in the same symbols. Format 1: USING BY REFERENCE and BY
      *> CONTENT, RETURNING, ON OVERFLOW, END-CALL. Format 2: the same
      *> with ON EXCEPTION and NOT ON EXCEPTION. Format 3: AS NESTED
      *> with BY REFERENCE, OMITTED, BY CONTENT of an expression and BY
      *> VALUE.
      *> The called programs change what they receive, so an operand
      *> passed another way than written shows: a BY CONTENT operand
      *> keeps its value, a BY REFERENCE operand does not. RETURNING
      *> gives 7 + 1 = 8.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W47441D2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(3) VALUE "AAA".
       01 B PIC X(3) VALUE "BBB".
       01 N PIC 9(3) VALUE 7.
       01 M PIC 9(3) VALUE 0.
       01 E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
<<         CALL "W14CF1" USING REFERENCE A CONTENT B RETURNING M
               OVERFLOW DISPLAY "NOT FOUND"
           END-CALL
           MOVE M TO E
           DISPLAY "1 " A " " B E
           MOVE "AAA" TO A
           MOVE 0 TO M
           CALL "W14CF1" USING A CONTENT B RETURNING M
               EXCEPTION DISPLAY "NOT FOUND"
               NOT EXCEPTION DISPLAY "FOUND"
           END-CALL
           MOVE M TO E
           DISPLAY "2 " A " " B E
           CALL "W14CF3" AS NESTED USING BY REFERENCE A OMITTED
               BY CONTENT N + 1 VALUE N
           END-CALL
           DISPLAY "3 " A
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W14CF1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LA PIC X(3).
       01 LB PIC X(3).
       01 LR PIC 9(3).
       PROCEDURE DIVISION USING LA LB RETURNING LR.
       SUB-P.
           MOVE LB TO LA
           MOVE "ZZZ" TO LB
           MOVE 8 TO LR
           GOBACK.
       END PROGRAM W14CF1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W14CF3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E PIC ZZ9.
       LINKAGE SECTION.
       01 LA PIC X(3).
       01 LB PIC X(3).
       01 LC PIC 9(3).
       01 LD PIC 9(3).
       PROCEDURE DIVISION USING BY REFERENCE LA OPTIONAL LB
               BY REFERENCE LC BY VALUE LD.
       SUB-P.
           IF LB IS OMITTED DISPLAY "OMITTED" END-IF
           MOVE LC TO E
           DISPLAY "CONTENT" E
           MOVE LD TO E
           DISPLAY "VALUE" E
           MOVE "NEW" TO LA
           GOBACK.
       END PROGRAM W14CF3.
       END PROGRAM W47441D2.
