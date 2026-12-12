*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1051-inline-by-value-formal-alphanumeric
*> rules: [SR-8.4.3.4.3-3, SR-14.9.23.3-15]
*> portable: unverified
*>---
      *> kb/Work PB1051 -- ISO 14.9.23.3 SR15 through the INLINE form (8.4.3.4.3 SR3 imports the syntax rules of
      *> 14.9.23.3; cite.py --check 14.9.23.3 "If identifier-5 or its corresponding formal parameter is specified
      *> with the BY VALUE phrase, identifier-5 shall be of class message-tag, numeric, object or pointer" -> OK
      *> 14.9.23.3 15)). The inline argument has no BY phrase; the FORMAL is BY VALUE, so (GR6 b)) the argument is
      *> BY VALUE and X, an alphanumeric item, is of a class that cannot be passed by value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1051N8.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CBVN8.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE CBVN8.
       01 X PIC X(4) VALUE "ABCD".
       01 TOT PIC S9(6) COMP-5.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE CBVN8 "NEW" RETURNING O.
           MOVE O :: "TWICE" (X) TO TOT.
           STOP RUN.
       END PROGRAM PB1051N8.

       IDENTIFICATION DIVISION.
       CLASS-ID. CBVN8 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. TWICE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC S9(4) COMP-5.
       01 R PIC S9(6) COMP-5.
       PROCEDURE DIVISION USING BY VALUE A RETURNING R.
           COMPUTE R = A * 2.
       END METHOD TWICE.
       END OBJECT.
       END CLASS CBVN8.
*>--- test
*> id: pb1548-inline-new-active-class
*> rules: [SR-8.4.3.4.3-4]
*> portable: unverified
*>---
      *> ISO §2023:8.4.3.4.3 SR4: "The data item referenced in the RETURNING phrase of the invoked method's procedure
      *> division header shall not be described with the ANY LENGTH clause or with the ACTIVE-CLASS phrase."
      *>                                                            cite.py: OK §2023:8.4.3.4.3 SR4
      *> §2023:16.2 gives BaseFactoryInterface's New the header `01 outObject usage object reference active-class.
      *> Procedure division returning outObject.` (cite.py: OK §2023:16.2), so New - although PB1548IC inherits it
      *> from BASE and `INVOKE PB1548IC "New" RETURNING O` is legal - cannot be invoked INLINE
      *> (kb/Work PB1548) -> COBOL2140.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1548IM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1548IC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           MOVE PB1548IC :: "New" :: "NAME" TO W
           STOP RUN.
       END PROGRAM PB1548IM.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1548IC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. NAME.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK PIC X(4).
       PROCEDURE DIVISION RETURNING LK.
           MOVE "IC" TO LK.
       END METHOD NAME.
       END OBJECT.
       END CLASS PB1548IC.
*>--- test
*> id: pb428-inline-invocation-returning-active-class
*> rules: [SR-8.4.3.4.3-4, SR-14.9.25.3-3]
*> portable: unverified
*>---
      *> ISO §2023:8.4.3.4.3 SR4: "The data item referenced in the RETURNING phrase
      *> of the invoked method's procedure division header shall not be
      *> described with the ANY LENGTH clause or with the ACTIVE-CLASS
      *> phrase."  Both arms would leave §2023:8.4.3.4.4 GR1b's "same
      *> description, class, and category" temporary undescribable at the
      *> point of reference — an ANY LENGTH item has no length until the
      *> activation and an ACTIVE-CLASS reference has no class until the
      *> runtime class of the receiver is known — which is why the same
      *> method is legal through an INVOKE statement with a written RETURNING
      *> identifier.  COBOL2140.
      *> THIS FIXTURE TAKES THE ACTIVE-CLASS ARM; its ANY LENGTH twin is
      *> pb1167-inline-invocation-returning-any-length.  kb/Work PB428, PB1167.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB428N4.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB428N4C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE PB428N4C.
       01 W   USAGE OBJECT REFERENCE PB428N4C.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB428N4C "NEW" RETURNING OBJ.
           MOVE OBJ :: "CLONEME" TO W.
           STOP RUN.
       END PROGRAM PB428N4.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB428N4C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. CLONEME.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-OBJ USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION RETURNING LK-OBJ.
       MAIN.
           SET LK-OBJ TO SELF.
       END METHOD CLONEME.
       END OBJECT.
       END CLASS PB428N4C.
