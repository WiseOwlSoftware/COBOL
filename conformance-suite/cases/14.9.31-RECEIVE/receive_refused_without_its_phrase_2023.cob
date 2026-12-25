      *>--- conformance-case
      *> id: receive_refused_without_its_phrase_2023
      *> rules: [GR-14.9.31.4-5]
      *> accept: {from: 2023}
      *> requires: [A.3-4, A.3-46]
      *> source-format: fixed
      *>---
      *> §2023:14.9.31.4 GR5 b), an unsuccessful RECEIVE statement
      *> without the ON EXCEPTION phrase: 1. a WHEN phrase of the
      *> exception-checking PERFORM statement around it, from which
      *> "control is then transferred to the end of the RECEIVE
      *> statement": the statement after it, still in the PERFORM,
      *> is executed and counted; 2. "If there
      *> is no applicable WHEN phrase and there is an applicable USE
      *> declarative, control is transferred to that declarative",
      *> and then "to the end of the RECEIVE statement"; 3.
      *> "Otherwise, control is transferred to the end of the RECEIVE
      *> statement."
      *> The tags are made as in the test
      *> receive_from_a_tag_of_no_requestor_2023: a message tag
      *> filled with one character is refused, and with two
      *> characters at least one is not NULL. Each leg is counted
      *> once for each tag that is not NULL. In the WHEN leg the USE
      *> procedure is applicable as well, and is not executed.
      *> GR5 a): "If the ON EXCEPTION phrase is specified in the
      *> RECEIVE statement, control is transferred to
      *> imperative-statement-1." The third RECEIVE of the programs
      *> with the USE procedure has the phrase: the phrase is
      *> executed and the procedure is not, so USES stays TAGS.
      *> A fourth RECEIVE with the phrase stands in a PERFORM
      *> statement whose WHEN phrase names the condition: the phrase
      *> is executed again, and WHENS stays TAGS. A compiler that
      *> gives the WHEN phrase precedence, or runs both, shows it in
      *> WHENS.
       >>TURN EC-MCS CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RCVNOPH.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT.
          02 TAGS PIC 9 VALUE 0.
          02 WHENS PIC 9 VALUE 0.
          02 WHEN-ENDS PIC 9 VALUE 0.
          02 USES PIC 9 VALUE 0.
          02 ENDS PIC 9 VALUE 0.
          02 NONE-TAGS PIC 9 VALUE 0.
          02 NONE-ENDS PIC 9 VALUE 0.
          02 PHRASES PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "RCVNOPHA" USING CNT
           CALL "RCVNOPHB" USING CNT
           CALL "RCVNOPHC" USING CNT
           CALL "RCVNOPHD" USING CNT
           IF TAGS = 0 DISPLAY "NO TAG: WRONG" END-IF
           IF WHENS = TAGS AND WHEN-ENDS = TAGS
               DISPLAY "WHEN PHRASE EXECUTED"
           ELSE
               DISPLAY "WHEN PHRASE IS WRONG"
           END-IF
           IF USES = TAGS AND ENDS = TAGS
               DISPLAY "USE PROCEDURE EXECUTED"
           ELSE
               DISPLAY "USE PROCEDURE IS WRONG"
           END-IF
           IF PHRASES = TAGS + TAGS AND USES = TAGS
               DISPLAY "ON EXCEPTION PHRASE EXECUTED"
           ELSE
               DISPLAY "ON EXCEPTION PHRASE IS WRONG"
           END-IF
           IF NONE-TAGS = TAGS AND NONE-ENDS = TAGS
               DISPLAY "END OF THE STATEMENT"
           ELSE
               DISPLAY "END OF THE STATEMENT IS WRONG"
           END-IF
           STOP RUN.
       END PROGRAM RCVNOPH.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RCVNOPHA.
       OPTIONS.
           INITIALIZE ALL TO X"41".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T USAGE MESSAGE-TAG BASED.
       01 BUF PIC X(8).
       01 LEN PIC 9(4).
       LINKAGE SECTION.
       01 CNT.
          02 TAGS PIC 9.
          02 WHENS PIC 9.
          02 WHEN-ENDS PIC 9.
          02 USES PIC 9.
          02 ENDS PIC 9.
          02 NONE-TAGS PIC 9.
          02 NONE-ENDS PIC 9.
          02 PHRASES PIC 9.
       PROCEDURE DIVISION USING CNT.
       DECLARATIVES.
       D-1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-MCS.
       D-1-P.
           ADD 1 TO USES.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           ALLOCATE T
           IF T NOT = NULL
               ADD 1 TO TAGS
               PERFORM
                   RECEIVE FROM T GIVING BUF LEN END-RECEIVE
                   ADD 1 TO WHEN-ENDS
               WHEN EC-MCS
                   ADD 1 TO WHENS
               END-PERFORM
               RECEIVE FROM T GIVING BUF LEN END-RECEIVE
               ADD 1 TO ENDS
               RECEIVE FROM T GIVING BUF LEN
                   ON EXCEPTION ADD 1 TO PHRASES
               END-RECEIVE
               PERFORM
                   RECEIVE FROM T GIVING BUF LEN
                       ON EXCEPTION ADD 1 TO PHRASES
                   END-RECEIVE
               WHEN EC-MCS
                   ADD 1 TO WHENS
               END-PERFORM
           END-IF
           GOBACK.
       END PROGRAM RCVNOPHA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RCVNOPHB.
       OPTIONS.
           INITIALIZE ALL TO X"42".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T USAGE MESSAGE-TAG BASED.
       01 BUF PIC X(8).
       01 LEN PIC 9(4).
       LINKAGE SECTION.
       01 CNT.
          02 TAGS PIC 9.
          02 WHENS PIC 9.
          02 WHEN-ENDS PIC 9.
          02 USES PIC 9.
          02 ENDS PIC 9.
          02 NONE-TAGS PIC 9.
          02 NONE-ENDS PIC 9.
          02 PHRASES PIC 9.
       PROCEDURE DIVISION USING CNT.
       DECLARATIVES.
       D-1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-MCS.
       D-1-P.
           ADD 1 TO USES.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           ALLOCATE T
           IF T NOT = NULL
               ADD 1 TO TAGS
               PERFORM
                   RECEIVE FROM T GIVING BUF LEN END-RECEIVE
                   ADD 1 TO WHEN-ENDS
               WHEN EC-MCS
                   ADD 1 TO WHENS
               END-PERFORM
               RECEIVE FROM T GIVING BUF LEN END-RECEIVE
               ADD 1 TO ENDS
               RECEIVE FROM T GIVING BUF LEN
                   ON EXCEPTION ADD 1 TO PHRASES
               END-RECEIVE
               PERFORM
                   RECEIVE FROM T GIVING BUF LEN
                       ON EXCEPTION ADD 1 TO PHRASES
                   END-RECEIVE
               WHEN EC-MCS
                   ADD 1 TO WHENS
               END-PERFORM
           END-IF
           GOBACK.
       END PROGRAM RCVNOPHB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RCVNOPHC.
       OPTIONS.
           INITIALIZE ALL TO X"41".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T USAGE MESSAGE-TAG BASED.
       01 BUF PIC X(8).
       01 LEN PIC 9(4).
       LINKAGE SECTION.
       01 CNT.
          02 TAGS PIC 9.
          02 WHENS PIC 9.
          02 WHEN-ENDS PIC 9.
          02 USES PIC 9.
          02 ENDS PIC 9.
          02 NONE-TAGS PIC 9.
          02 NONE-ENDS PIC 9.
          02 PHRASES PIC 9.
       PROCEDURE DIVISION USING CNT.
       MAIN-P.
           ALLOCATE T
           IF T NOT = NULL
               ADD 1 TO NONE-TAGS
               RECEIVE FROM T GIVING BUF LEN END-RECEIVE
               ADD 1 TO NONE-ENDS
           END-IF
           GOBACK.
       END PROGRAM RCVNOPHC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RCVNOPHD.
       OPTIONS.
           INITIALIZE ALL TO X"42".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T USAGE MESSAGE-TAG BASED.
       01 BUF PIC X(8).
       01 LEN PIC 9(4).
       LINKAGE SECTION.
       01 CNT.
          02 TAGS PIC 9.
          02 WHENS PIC 9.
          02 WHEN-ENDS PIC 9.
          02 USES PIC 9.
          02 ENDS PIC 9.
          02 NONE-TAGS PIC 9.
          02 NONE-ENDS PIC 9.
          02 PHRASES PIC 9.
       PROCEDURE DIVISION USING CNT.
       MAIN-P.
           ALLOCATE T
           IF T NOT = NULL
               ADD 1 TO NONE-TAGS
               RECEIVE FROM T GIVING BUF LEN END-RECEIVE
               ADD 1 TO NONE-ENDS
           END-IF
           GOBACK.
       END PROGRAM RCVNOPHD.
