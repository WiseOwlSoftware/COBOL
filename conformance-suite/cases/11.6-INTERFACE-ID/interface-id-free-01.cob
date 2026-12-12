*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb303_as_interface_id_literal
*> rules: [SR-11.6.3-1, FMT-11.6.2]
*> portable: unverified
*>---
       *> kb/Work PB303 - the AS-phrase literal screen is ONE screen serving five
       *> clauses that state one rule.  Each paragraph gets its own negative so a
       *> regression that unwires ONE call site cannot hide behind the other four.
       *> ISO 11.6.3 syntax rule 1, on the INTERFACE-ID paragraph (ISO 11.6.2).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. PB303IQ AS SPACE.
       PROCEDURE DIVISION.
       END INTERFACE PB303IQ.
*>--- test
*> id: pb759-parameter-not-in-repository
*> rules: [SR-11.6.3-4]
*> portable: unverified
*>---
      *> kb/Work PB759 -- ISO 11.6.3 SR4: "Parameter-name-1 shall be a name specified in a class-specifier or
      *> an interface-specifier in the REPOSITORY paragraph of this interface definition."  PB759NRI's USING
      *> clause names T, and the interface has no REPOSITORY paragraph at all -> COBOL2239.  Diagnosed on
      *> the definition itself, although nothing expands it: every expansion would inherit the defect.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. PB759NRI USING T.
       END INTERFACE PB759NRI.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB759NR.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM PB759NR.
*>--- test
*> id: pb1502-interface-inherits-conflicting-prototypes
*> rules: [SR-11.6.3-5]
*> portable: unverified
*>---
      *> ISO 11.6.3 SR5 (cite.py --check 11.6.3 "If a given method-name is inherited from more than one interface, the
      *> method prototype in each inherited interface shall be such that this interface conforms to all inherited
      *> interfaces" -> OK 11.6.3 5)) and 9.3.10 ("The inheriting interface shall always conform to each of the
      *> inherited interfaces"): N5C inherits SPEAK from N5A (one formal) and from N5B (none), and one method SPEAK
      *> cannot conform to both (9.3.8.2.3 rule 1: the same number of formal parameters).  Before PB1502 the
      *> violation surfaced only when a class IMPLEMENTS N5C; N5C itself, implemented by nothing, was accepted.
      *> COBOL2762 on the inheriting interface.  kb/Work PB1502.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1502N1.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
       END PROGRAM PB1502N1.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. N5A.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X PIC 9.
       PROCEDURE DIVISION USING X.
       END METHOD SPEAK.
       END INTERFACE N5A.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. N5B.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       PROCEDURE DIVISION.
       END METHOD SPEAK.
       END INTERFACE N5B.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. N5C INHERITS FROM N5A N5B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE N5A
           INTERFACE N5B.
       END INTERFACE N5C.
*>--- test
*> id: pb1502_interface_inherits_legal
*> rules: [SR-11.6.3-5, SR-11.6.3-6]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1502 -- the LEGAL side of interface multiple inheritance (ISO 11.6.3 SR5 / SR6; 9.3.10).
      *> (1) SR5 (cite.py --check 11.6.3 "If a given method-name is inherited from more than one interface, the method
      *>     prototype in each inherited interface shall be such that this interface conforms to all inherited
      *>     interfaces" -> OK 11.6.3 5)): ICA and ICB declare the IDENTICAL prototype SPEAK, ICC inherits both, so ICC
      *>     conforms to both (a diamond is not a conflict either: ICD inherits ICC and ICA).  A class implementing ICC
      *>     implements the one SPEAK, and INVOKE through an ICC reference reaches it.
      *> (2) SR5 with a COVARIANT pair: IRU's SPEAK returns a universal object reference and IRK's returns a KCL
      *>     reference.  Inheriting both, IRM presents the one that conforms to the other (9.3.8.2.3 rule 5 a): a class
      *>     reference is an object reference), so IRM conforms to both; a class implementing IRM with a KCL-returning
      *>     SPEAK conforms to each.
      *> (3) SR6 (cite.py --check 11.6.3 "A given interface-name shall not appear more than once in an INHERITS
      *>     clause" -> OK 11.6.3 6)) is about the WRITTEN interface-name: ALX and ALY are two REPOSITORY names for the
      *>     one externalized interface "EXT-ALI" (12.3.8.3), so ALB INHERITS FROM ALX ALY writes no name twice and
      *>     inherits ONE interface.  A class implementing ALB answers INVOKE through an ALB reference.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1502L.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS IMPCC
           CLASS IMPRM
           CLASS IMPAB
           INTERFACE ICC
           INTERFACE ICD
           INTERFACE IRM
           INTERFACE ALB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O1 USAGE OBJECT REFERENCE IMPCC.
       01 O2 USAGE OBJECT REFERENCE IMPRM.
       01 O3 USAGE OBJECT REFERENCE IMPAB.
       01 VC USAGE OBJECT REFERENCE ICC.
       01 VD USAGE OBJECT REFERENCE ICD.
       01 VR USAGE OBJECT REFERENCE IRM.
       01 VA USAGE OBJECT REFERENCE ALB.
       01 UR USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE IMPCC "NEW" RETURNING O1.
           SET VC TO O1.
           INVOKE VC "SPEAK".
           SET VD TO O1.
           INVOKE VD "SPEAK".
           INVOKE IMPRM "NEW" RETURNING O2.
           SET VR TO O2.
           INVOKE VR "SPEAK" RETURNING UR.
           INVOKE UR "WHO".
           INVOKE IMPAB "NEW" RETURNING O3.
           SET VA TO O3.
           INVOKE VA "PING".
           GOBACK.
       END PROGRAM PB1502L.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. ICA.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       PROCEDURE DIVISION.
       END METHOD SPEAK.
       END INTERFACE ICA.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. ICB.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       PROCEDURE DIVISION.
       END METHOD SPEAK.
       END INTERFACE ICB.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. ICC INHERITS FROM ICA ICB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE ICA
           INTERFACE ICB.
       END INTERFACE ICC.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. ICD INHERITS FROM ICC ICA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE ICC
           INTERFACE ICA.
       END INTERFACE ICD.

       IDENTIFICATION DIVISION.
       CLASS-ID. IMPCC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE ICD.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS ICD.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       PROCEDURE DIVISION.
           DISPLAY "SPEAK".
       END METHOD SPEAK.
       END OBJECT.
       END CLASS IMPCC.

       IDENTIFICATION DIVISION.
       CLASS-ID. KCL INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. WHO.
       PROCEDURE DIVISION.
           DISPLAY "KCL".
       END METHOD WHO.
       END OBJECT.
       END CLASS KCL.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. IRU.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION RETURNING R.
       END METHOD SPEAK.
       END INTERFACE IRU.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. IRK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS KCL.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE KCL.
       PROCEDURE DIVISION RETURNING R.
       END METHOD SPEAK.
       END INTERFACE IRK.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. IRM INHERITS FROM IRU IRK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE IRU
           INTERFACE IRK.
       END INTERFACE IRM.

       IDENTIFICATION DIVISION.
       CLASS-ID. IMPRM INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS KCL
           INTERFACE IRM.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS IRM.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE KCL.
       PROCEDURE DIVISION RETURNING R.
           INVOKE KCL "NEW" RETURNING R.
       END METHOD SPEAK.
       END OBJECT.
       END CLASS IMPRM.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. ALI AS "EXT-ALI".
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       END METHOD PING.
       END INTERFACE ALI.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. ALB INHERITS FROM ALX ALY.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE ALX AS "EXT-ALI"
           INTERFACE ALY AS "EXT-ALI".
       END INTERFACE ALB.

       IDENTIFICATION DIVISION.
       CLASS-ID. IMPAB INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE ALB.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS ALB.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
           DISPLAY "PING".
       END METHOD PING.
       END OBJECT.
       END CLASS IMPAB.
*>--- test
*> id: pb1502-interface-inherits-same-name-twice
*> rules: [SR-11.6.3-6]
*> portable: unverified
*>---
      *> ISO 11.6.3 SR6 (cite.py --check 11.6.3 "A given interface-name shall not appear more than once in an
      *> INHERITS clause" -> OK 11.6.3 6)): N6B writes N6A twice -- once in capitals, once not, which are ONE
      *> user-defined word (8.1.3.2 GR3).  The rule is keyed on the WRITTEN interface-name (the alias pair in
      *> conformance:cases/11.6-INTERFACE-ID/pb1502_interface_inherits_legal is legal).  COBOL2791.  kb/Work PB1502.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1502N4.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
       END PROGRAM PB1502N4.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. N6A.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       END METHOD PING.
       END INTERFACE N6A.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. N6B INHERITS FROM N6A n6a.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE N6A.
       END INTERFACE N6B.
