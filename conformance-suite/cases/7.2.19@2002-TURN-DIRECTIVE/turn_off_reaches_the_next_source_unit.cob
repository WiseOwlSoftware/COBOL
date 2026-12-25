      *>--- conformance-case
      *> id: turn_off_reaches_the_next_source_unit
      *> rules: [2002-GR-7.2.19.3-6, 2014-GR-7.3.20.3-7, GR-7.3.25.4-8]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:7.2.19.3 GR6 (§2014:7.3.20.3 GR7, §2023:7.3.25.4 GR8):
      *> with OFF, checking "is disabled for all procedure division
      *> statements and procedure division headers that follow in the
      *> compilation group and remains disabled until another TURN
      *> directive" with ON. M30TOA reads an empty file at end with
      *> checking on, and the last exception status is EC-I-O-AT-END.
      *> The OFF stands in its procedure division; M30TOB, the next
      *> source unit of the group, follows it, so the same READ sets
      *> no exception status there. A compiler that ends the effect of
      *> the directive with its source unit, and takes the state at the
      *> head of the group again, prints CHECKED twice.
       >>TURN EC-I-O-AT-END CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M30TOA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "M30TOA.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1
           CLOSE F1
           OPEN INPUT F1
           SET LAST EXCEPTION TO OFF
           READ F1 AT END
               IF FUNCTION EXCEPTION-STATUS = "EC-I-O-AT-END"
                   DISPLAY "FIRST UNIT CHECKED"
               ELSE
                   DISPLAY "FIRST UNIT NOT CHECKED"
               END-IF
           END-READ
           CLOSE F1.
       >>TURN EC-I-O-AT-END CHECKING OFF
       NEXT-P.
           CALL "M30TOB"
           STOP RUN.
       END PROGRAM M30TOA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M30TOB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F2 ASSIGN TO "M30TOB.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  F2.
       01  R2 PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F2
           CLOSE F2
           OPEN INPUT F2
           SET LAST EXCEPTION TO OFF
           READ F2 AT END
               IF FUNCTION EXCEPTION-STATUS = SPACES
                   DISPLAY "SECOND UNIT NOT CHECKED"
               ELSE
                   DISPLAY "SECOND UNIT CHECKED"
               END-IF
           END-READ
           CLOSE F2
           GOBACK.
       END PROGRAM M30TOB.
