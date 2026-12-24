       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8BRPC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM C8BRPP
           PROGRAM C8BRPD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9(4).
       01  B USAGE BINARY-LONG.
       01  R PIC 9(4).
       01  E1 PIC ZZZ9.
       01  E2 PIC ZZZ9.
       01  E3 PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 5 TO A
           MOVE 7 TO B
           CALL C8BRPP USING A OMITTED B RETURNING R
           PERFORM SHOW-P
           CALL C8BRPP USING A "opt" 2 + 3 RETURNING R
           PERFORM SHOW-P
           MOVE 5 TO A
           MOVE 7 TO B
           CALL C8BRPD USING A OMITTED B RETURNING R
           PERFORM SHOW-P
           CALL C8BRPD USING A "opt" 2 + 3 RETURNING R
           PERFORM SHOW-P
           GOBACK.
       SHOW-P.
           MOVE A TO E1
           MOVE B TO E2
           MOVE R TO E3
           DISPLAY E1 E2 E3.
       END PROGRAM C8BRPC.
