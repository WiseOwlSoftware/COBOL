      *>--- conformance-case
      *> id: pb8125_typed_pointer_table_element
      *> rules: [GR-14.8.2.3.2-4, 2002-GR-8.5.3-p6,
      *>    2002-SR-14.7.1.2.1-p2, 2014-GR-8.5.3-p6,
      *>    2014-SR-14.8.1.2.1-p2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8125. ISO 14.8.2.3.2 (2002 14.7.1.2.1, 2014
      *> 14.8.1.2.1): "If either is a restricted pointer, both shall
      *> be restricted and of the same type", and 8.5.3.1 (2002 and
      *> 2014 8.5.3): two typed items are of the same type when their
      *> TYPE clauses reference equivalent type declarations,
      *> compared by "each elementary item in one type declaration".
      *> The OCCURS clause of P and Q is in no type declaration DT or
      *> PT (a level-1 entry has none, 13.18.38.3 SR1), so an element
      *> of each table is of the type of the formal parameter of
      *> every activated unit: a function (D, P), a nested program
      *> (N) and a method found through a universal object reference
      *> (U). Each unit reports whether the pointer it got is NULL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8125PA IS PROTOTYPE.
       PROCEDURE DIVISION.
       END PROGRAM PB8125PA.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB8125DN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC TYPEDEF STRONG.
          05 A PIC X.
       01 DT TYPEDEF USAGE POINTER TO REC.
       LINKAGE SECTION.
       01 L-P TYPE DT.
       01 L-N PIC 9.
       PROCEDURE DIVISION USING L-P RETURNING L-N.
           IF L-P = NULL MOVE 3 TO L-N ELSE MOVE 2 TO L-N END-IF
           GOBACK.
       END FUNCTION PB8125DN.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB8125PN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM PB8125PA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PT TYPEDEF USAGE PROGRAM-POINTER TO PB8125PA.
       LINKAGE SECTION.
       01 L-P TYPE PT.
       01 L-N PIC 9.
       PROCEDURE DIVISION USING L-P RETURNING L-N.
           IF L-P = NULL MOVE 3 TO L-N ELSE MOVE 2 TO L-N END-IF
           GOBACK.
       END FUNCTION PB8125PN.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB8125CL INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC TYPEDEF STRONG.
          05 A PIC X.
       01 DT TYPEDEF USAGE POINTER TO REC.
       PROCEDURE DIVISION.
       METHOD-ID. SHOWP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-P TYPE DT.
       PROCEDURE DIVISION USING L-P.
           IF L-P = NULL
               DISPLAY "U NULL"
           ELSE
               DISPLAY "U SET"
           END-IF
           GOBACK.
       END METHOD SHOWP.
       END OBJECT.
       END CLASS PB8125CL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8125TP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB8125CL
           PROGRAM PB8125PA
           FUNCTION PB8125DN
           FUNCTION PB8125PN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC TYPEDEF STRONG GLOBAL.
          05 A PIC X.
       01 DT TYPEDEF GLOBAL USAGE POINTER TO REC.
       01 PT TYPEDEF USAGE PROGRAM-POINTER TO PB8125PA.
       01 T TYPEDEF STRONG.
          05 P TYPE DT OCCURS 3.
          05 Q TYPE PT OCCURS 2.
       01 G TYPE T.
       01 X TYPE REC.
       01 O USAGE OBJECT REFERENCE.
       01 N PIC 9.
       PROCEDURE DIVISION.
       MAIN-1.
           SET P(1) P(2) P(3) TO NULL
           SET P(2) TO ADDRESS OF X
           SET Q(1) TO NULL
           SET Q(2) TO ADDRESS OF PROGRAM PB8125PA
           MOVE PB8125DN(P(1)) TO N
           DISPLAY "D1=" N
           MOVE PB8125DN(P(2)) TO N
           DISPLAY "D2=" N
           MOVE PB8125PN(Q(1)) TO N
           DISPLAY "P1=" N
           MOVE PB8125PN(Q(2)) TO N
           DISPLAY "P2=" N
           CALL "PB8125SB" AS NESTED USING P(1)
           CALL "PB8125SB" AS NESTED USING P(2)
           INVOKE PB8125CL "NEW" RETURNING O
           INVOKE O "SHOWP" USING P(1)
           INVOKE O "SHOWP" USING P(2)
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8125SB.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-P TYPE DT.
       PROCEDURE DIVISION USING L-P.
           IF L-P = NULL
               DISPLAY "N NULL"
           ELSE
               DISPLAY "N SET"
           END-IF
           GOBACK.
       END PROGRAM PB8125SB.
       END PROGRAM PB8125TP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8125PA.
       PROCEDURE DIVISION.
           GOBACK.
       END PROGRAM PB8125PA.
