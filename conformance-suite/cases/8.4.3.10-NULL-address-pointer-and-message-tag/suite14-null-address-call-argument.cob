      *>--- conformance-case
      *> id: suite14-null-address-call-argument
      *> rules: [2002-SR-8.4.2.10.2-1, 2014-SR-8.4.2.10.2-1,
      *>    SR-8.4.3.10.3-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite14_null_address_contexts_control
      *> source-format: fixed
      *>---
      *> §2014:8.4.2.10.2 SR1: the predefined address may be "an
      *> argument in a program-prototype format CALL statement"; the
      *> marked CALL statement names its program by a literal and has
      *> no NESTED phrase, so it is not of that format.
      *> §2002:8.4.2.10.2 SR1 and §2023:8.4.3.10.3 SR1 have the same
      *> list.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. FW3E104E6.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L-P USAGE POINTER.
       01  L-R PIC X(4).
       PROCEDURE DIVISION USING BY VALUE L-P RETURNING L-R.
           IF L-P = NULL
               MOVE "NULL" TO L-R
           ELSE
               MOVE "ADDR" TO L-R
           END-IF
           GOBACK.
       END FUNCTION FW3E104E6.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W3E104E6.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION FW3E104E6.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  P1 USAGE POINTER.
       01  X PIC X VALUE "A".
       01  R PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           SET P1 TO ADDRESS OF X
           MOVE FW3E104E6 (P1) TO R
           DISPLAY R
           SET P1 TO NULL
           IF NULL = P1 DISPLAY "SET" END-IF
           SET P1 TO ADDRESS OF X
           INITIALIZE P1 REPLACING DATA-POINTER DATA BY NULL
           IF P1 = NULL DISPLAY "INITIALIZE" END-IF
           MOVE FW3E104E6 (NULL) TO R
           DISPLAY R
           IF X = "B"
<<             CALL "W3E104E6" USING NULL
           END-IF
           STOP RUN.
       END PROGRAM W3E104E6.
