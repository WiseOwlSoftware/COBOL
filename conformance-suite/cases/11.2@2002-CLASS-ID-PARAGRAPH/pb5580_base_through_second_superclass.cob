      *>--- conformance-case
      *> id: pb5580_base_through_second_superclass
      *> rules: [2002-GR-11.2.3-2, 2002-GR-11.2.3-4, 2014-GR-11.3.3-2]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.9]
      *> source-format: fixed
      *>---
      *> kb/Work PB5580 - a class whose SECOND superclass alone brings
      *> the standard class BASE. P58GC INHERITS FROM P58GA P58GB; only
      *> P58GB inherits BASE, so New (16.2.1) reaches P58GC through its
      *> second superclass (2002 9.3.9: the subclass "inherits from one
      *> or more classes" and "has all the methods defined for the
      *> inherited class definition or definitions"). Expected lines:
      *> A AAAA / B BBBB - one P58GC object holds P58GA's and P58GB's
      *>   data (11.2.3 GR2, 9.3.9).
      *> WHO P58GA after each - SELF "WHO" binds on the runtime class
      *>   (8.4.2.8.3 GR2); P58GC's lineage inspects P58GA before P58GB
      *>   (9.3.5 item L2.2, left to right), so P58GA's WHO, even from
      *>   P58GB's own SHOWB.
      *> A ZZZZ / B ==== - O2 has its own copy of each class's data
      *>   (9.3.9: "Each instance object has its own copy").
      *> the third pair - the same object through references of class
      *>   P58GA and P58GB (9.3.5: the class of the object binds).
      *> BUMP 1, 2, then 1 - P58GC's factory has its own copy of
      *>   P58GA's factory data (9.3.9), distinct from P58GA's.
      *> Fails if a class of several superclasses must name the one
      *> that inherits BASE first, or if the data or the method order
      *> follows the derivation instead of the INHERITS clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5580G.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P58GA
           CLASS P58GB
           CLASS P58GC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O  USAGE OBJECT REFERENCE P58GC.
       01 O2 USAGE OBJECT REFERENCE P58GC.
       01 A  USAGE OBJECT REFERENCE P58GA.
       01 B  USAGE OBJECT REFERENCE P58GB.
       01 N  PIC 9.
       01  N-E PIC X.
       PROCEDURE DIVISION.
           INVOKE P58GC "NEW" RETURNING O.
           INVOKE P58GC "NEW" RETURNING O2.
           INVOKE O "SETA" USING "AAAA".
           INVOKE O "SETB" USING "BBBB".
           INVOKE O2 "SETA" USING "ZZZZ".
           INVOKE O "SHOWA".
           INVOKE O "SHOWB".
           INVOKE O2 "SHOWA".
           INVOKE O2 "SHOWB".
           SET A TO O.
           INVOKE A "SHOWA".
           SET B TO O.
           INVOKE B "SHOWB".
           INVOKE P58GC "BUMP" RETURNING N.
           MOVE N TO N-E
           DISPLAY "P58GC BUMP " N-E.
           INVOKE P58GC "BUMP" RETURNING N.
           MOVE N TO N-E
           DISPLAY "P58GC BUMP " N-E.
           INVOKE P58GA "BUMP" RETURNING N.
           MOVE N TO N-E
           DISPLAY "P58GA BUMP " N-E.
           STOP RUN.
       END PROGRAM PB5580G.

       IDENTIFICATION DIVISION.
       CLASS-ID. P58GA.
       IDENTIFICATION DIVISION.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FN PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       METHOD-ID. BUMP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9.
       PROCEDURE DIVISION RETURNING R.
           ADD 1 TO FN.
           MOVE FN TO R.
       END METHOD BUMP.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AV PIC X(4) VALUE "----".
       PROCEDURE DIVISION.
       METHOD-ID. SETA.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC X(4).
       PROCEDURE DIVISION USING P.
           MOVE P TO AV.
       END METHOD SETA.
       METHOD-ID. SHOWA.
       PROCEDURE DIVISION.
           DISPLAY "A " AV.
           INVOKE SELF "WHO".
       END METHOD SHOWA.
       METHOD-ID. WHO.
       PROCEDURE DIVISION.
           DISPLAY "WHO P58GA".
       END METHOD WHO.
       END OBJECT.
       END CLASS P58GA.

       IDENTIFICATION DIVISION.
       CLASS-ID. P58GB INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BV PIC X(4) VALUE "====".
       PROCEDURE DIVISION.
       METHOD-ID. SETB.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC X(4).
       PROCEDURE DIVISION USING P.
           MOVE P TO BV.
       END METHOD SETB.
       METHOD-ID. SHOWB.
       PROCEDURE DIVISION.
           DISPLAY "B " BV.
           INVOKE SELF "WHO".
       END METHOD SHOWB.
       METHOD-ID. WHO.
       PROCEDURE DIVISION.
           DISPLAY "WHO P58GB".
       END METHOD WHO.
       END OBJECT.
       END CLASS P58GB.

       IDENTIFICATION DIVISION.
       CLASS-ID. P58GC INHERITS FROM P58GA P58GB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P58GA
           CLASS P58GB.
       END CLASS P58GC.
