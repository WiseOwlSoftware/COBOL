      *>--- conformance-case
      *> id: signature_from_a_prototype_and_from_a_definition
      *> rules: [GR-8.13-p1, GR-8.13-p2]
      *> accept: {from: 2023}
      *> requires: [A.3-16]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.13: the external repository "contains all information
      *> required for activating programs, functions, or methods",
      *> among it the parameters, "the manner of receiving parameters
      *> (by reference or by value) and whether they are optional or
      *> not", and the returning item. "Whether the information is
      *> taken from a prototype or a definition, the information stored
      *> in the external repository about the signature of a program or
      *> a function is the same."
      *> C8BRP has a prototype before the caller and its definition
      *> after it; C8BRQ has only a definition, before the caller. Both
      *> have the same signature and the same statements. The CALL
      *> names the program alone, so what it does with the arguments
      *> comes from the signature: the first is passed by reference
      *> (its new value is seen), the second may be OMITTED, the third
      *> is passed by value (its new value is not seen, and an
      *> expression is allowed), and the result is returned. 5 + 1 + 7
      *> + 1 = 14, then 6 + 1 + 5 + 1 = 13.
      *> Fails if a part of the signature is not known to the caller
      *> (the CALL is refused, or the third argument is passed by
      *> reference), or if the four lines for C8BRQ are not those for
      *> C8BRP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8BRP IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01  P-REF PIC 9(4).
       01  P-VAL USAGE BINARY-LONG.
       01  P-OPT PIC X(3).
       01  P-RET PIC 9(4).
       PROCEDURE DIVISION USING BY REFERENCE P-REF OPTIONAL P-OPT
               BY VALUE P-VAL RETURNING P-RET.
       END PROGRAM C8BRP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8BREPO.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "C8BREPC"
           STOP RUN.
       END PROGRAM C8BREPO.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8BRQ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E PIC ZZZ9.
       LINKAGE SECTION.
       01  P-REF PIC 9(4).
       01  P-VAL USAGE BINARY-LONG.
       01  P-OPT PIC X(3).
       01  P-RET PIC 9(4).
       PROCEDURE DIVISION USING BY REFERENCE P-REF OPTIONAL P-OPT
               BY VALUE P-VAL RETURNING P-RET.
       MAIN-P.
           MOVE P-VAL TO E
           IF P-OPT IS OMITTED DISPLAY "OMITTED" E
           ELSE DISPLAY P-OPT E END-IF
           ADD 1 TO P-REF
           ADD 1 TO P-VAL
           ADD P-REF P-VAL GIVING P-RET
           GOBACK.
       END PROGRAM C8BRQ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8BREPC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM C8BRP
           PROGRAM C8BRQ.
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
           CALL C8BRP USING A OMITTED B RETURNING R
           PERFORM SHOW-P
           CALL C8BRP USING A "opt" 2 + 3 RETURNING R
           PERFORM SHOW-P
           MOVE 5 TO A
           MOVE 7 TO B
           CALL C8BRQ USING A OMITTED B RETURNING R
           PERFORM SHOW-P
           CALL C8BRQ USING A "opt" 2 + 3 RETURNING R
           PERFORM SHOW-P
           GOBACK.
       SHOW-P.
           MOVE A TO E1
           MOVE B TO E2
           MOVE R TO E3
           DISPLAY E1 E2 E3.
       END PROGRAM C8BREPC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8BRP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E PIC ZZZ9.
       LINKAGE SECTION.
       01  P-REF PIC 9(4).
       01  P-VAL USAGE BINARY-LONG.
       01  P-OPT PIC X(3).
       01  P-RET PIC 9(4).
       PROCEDURE DIVISION USING BY REFERENCE P-REF OPTIONAL P-OPT
               BY VALUE P-VAL RETURNING P-RET.
       MAIN-P.
           MOVE P-VAL TO E
           IF P-OPT IS OMITTED DISPLAY "OMITTED" E
           ELSE DISPLAY P-OPT E END-IF
           ADD 1 TO P-REF
           ADD 1 TO P-VAL
           ADD P-REF P-VAL GIVING P-RET
           GOBACK.
       END PROGRAM C8BRP.
