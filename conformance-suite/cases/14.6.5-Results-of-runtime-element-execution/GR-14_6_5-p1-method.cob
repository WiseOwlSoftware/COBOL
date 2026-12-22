      *>--- conformance-case
      *> id: GR-14_6_5-p1-method
      *> rules: [GR-14.6.5-p1, GR-14.6.5-p2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.6.5 (GR-14.6.5-p1): "The result of the execution of
      *> a program, function, or method that specifies a RETURNING
      *> phrase in its ..."
      *> A property method's returning item is the value of the
      *> identifier: each line prints it.
       IDENTIFICATION DIVISION.
       CLASS-ID. COUNTER-F2 INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9(3) VALUE 7 PROPERTY.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS COUNTER-F2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PROPTEST-F2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS COUNTER-F2
           PROPERTY CNT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE COUNTER-F2.
       01 WS PIC 9(3).
       01 WS-E PIC ZZ9.
       PROCEDURE DIVISION.
           INVOKE COUNTER-F2 "NEW" RETURNING OBJ
           MOVE CNT OF OBJ TO WS
           MOVE WS TO WS-E
           DISPLAY WS-E
           MOVE 42 TO CNT OF OBJ
           MOVE CNT OF OBJ TO WS
           MOVE WS TO WS-E
           DISPLAY WS-E
           COMPUTE WS = CNT OF OBJ + 1
           MOVE WS TO WS-E
           DISPLAY WS-E
           STOP RUN.
       END PROGRAM PROPTEST-F2.
