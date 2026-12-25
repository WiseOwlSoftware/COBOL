      *>--- conformance-case
      *> id: suite14_null_address_contexts_control
      *> rules: [2002-SR-8.4.2.10.2-1, 2014-SR-8.4.2.10.2-1,
      *>    SR-8.4.3.10.3-1, 2002-SR-8.4.2.2.2-8]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of suite14-null-address-call-argument.
      *> §2014:8.4.2.10.2 SR1 (§2002:8.4.2.10.2 SR1, §2023:8.4.3.10.3
      *> SR1) lists the places of the predefined address NULL: here the
      *> sending operand of SET and INITIALIZE, an argument of a
      *> function with a prototype, and a relation condition.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. FW87DD796.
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
       END FUNCTION FW87DD796.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W87DD796.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION FW87DD796.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  P1 USAGE POINTER.
       01  X PIC X VALUE "A".
       01  R PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           SET P1 TO ADDRESS OF X
           MOVE FW87DD796 (P1) TO R
           DISPLAY R
           SET P1 TO NULL
           IF NULL = P1 DISPLAY "SET" END-IF
           SET P1 TO ADDRESS OF X
           INITIALIZE P1 REPLACING DATA-POINTER DATA BY NULL
           IF P1 = NULL DISPLAY "INITIALIZE" END-IF
           MOVE FW87DD796 (NULL) TO R
           DISPLAY R
           IF X = "B"
               CALL "W87DD796" USING X
           END-IF
           STOP RUN.
       END PROGRAM W87DD796.
