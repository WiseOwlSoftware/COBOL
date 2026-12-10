*>--- conformance-case
*> id: pb6378_receiver_subscript_function_once
*> rules: [GR-8.4.3.4.4-1]
*> accept: [2002]
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB6378 - an inline method invocation resolves its identifier-1 ONCE.
      *> ISO/IEC 1989:2023 14.6.4: "item identification is done for an identifier as the first step in the
      *> evaluation of that identifier"; a function-bearing subscript of the receiver is part of that identifier,
      *> so the user-defined function it contains is activated once per execution of the invocation.
      *> Expected values are DERIVED: PB6378IX displays "IX" on each activation and returns 2, so
      *>   1   DISPLAY of OBJ OF T (PB6378IX) :: "GETNAME" activates the function once -> one "IX" line, then "1=SECOND ".
      *>   2   the same receiver in a MOVE -> one more "IX" line, then "2=SECOND ".
      *> Two activations per invocation would print two "IX" lines before each result.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB6378IX.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-IX PIC 9(4).
       PROCEDURE DIVISION RETURNING L-IX.
           DISPLAY "IX"
           MOVE 2 TO L-IX
           GOBACK.
       END FUNCTION PB6378IX.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6378P.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB6378C
           FUNCTION PB6378IX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TT TYPEDEF STRONG.
          05 OBJ USAGE OBJECT REFERENCE PB6378C OCCURS 3.
       01 T TYPE TT.
       01 W  PIC X(8).
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB6378C "NEW" RETURNING OBJ OF T (1).
           INVOKE PB6378C "NEW" RETURNING OBJ OF T (2).
           INVOKE OBJ OF T (2) "SETNM" USING BY CONTENT "SECOND  ".
           DISPLAY "1=" OBJ OF T (FUNCTION PB6378IX) :: "GETNAME".
           MOVE OBJ OF T (FUNCTION PB6378IX) :: "GETNAME" TO W.
           DISPLAY "2=" W.
           STOP RUN.
       END PROGRAM PB6378P.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB6378C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NM PIC X(8).
       PROCEDURE DIVISION.
       METHOD-ID. SETNM.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-NM PIC X(8).
       PROCEDURE DIVISION USING LK-NM.
       MAIN.
           MOVE LK-NM TO NM.
       END METHOD SETNM.
       METHOD-ID. GETNAME.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-NAME PIC X(8).
       PROCEDURE DIVISION RETURNING LK-NAME.
       MAIN.
           MOVE NM TO LK-NAME.
       END METHOD GETNAME.
       END OBJECT.
       END CLASS PB6378C.
