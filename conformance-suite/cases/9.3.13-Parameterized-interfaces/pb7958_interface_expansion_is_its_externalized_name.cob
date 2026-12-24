      *>--- conformance-case
      *> id: pb7958_interface_expansion_is_its_externalized_name
      *> rules: [GR-9.3.13-p4, 2002-GR-9.3.13-p4, 2014-GR-9.3.13-p4]
      *> accept: {from: 2002}
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> kb/Work PB7958. "Within a run unit, two interfaces with the
      *> same externalized interface-name that are created by
      *> expanding the same parameterized interface with the same
      *> actual parameters are the same interface instance" (2002,
      *> 2014 and 2023 9.3.13). The object definition of Impl
      *> implements "ElemHolder" under the word IA. MAINP names that
      *> interface IB, so a reference described with IB may hold an
      *> object of Impl and invoke the method through it. IA in MAINP
      *> is "OtherHolder", the expansion of Elem2: an interface of its
      *> own, which Impl does not implement and no object is sent to.
       IDENTIFICATION DIVISION.
       CLASS-ID. Elem INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS Elem.
       IDENTIFICATION DIVISION.
       CLASS-ID. Elem2 INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS Elem2.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. Holder USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS T.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. Say AS "Say".
       DATA DIVISION.
       LINKAGE SECTION.
       01 P USAGE OBJECT REFERENCE T.
       PROCEDURE DIVISION USING P.
       END METHOD Say.
       END INTERFACE Holder.
       IDENTIFICATION DIVISION.
       CLASS-ID. Impl INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS Elem
           INTERFACE Holder
           INTERFACE IA AS "ElemHolder" EXPANDS Holder USING Elem.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS IA.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. Say AS "Say".
       DATA DIVISION.
       LINKAGE SECTION.
       01 P USAGE OBJECT REFERENCE Elem.
       PROCEDURE DIVISION USING P.
           IF P = NULL
               DISPLAY "SAY"
           END-IF
           GOBACK.
       END METHOD Say.
       END OBJECT.
       END CLASS Impl.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Elem
           CLASS Elem2
           CLASS Impl
           INTERFACE Holder
           INTERFACE IB AS "ElemHolder" EXPANDS Holder
               USING Elem
           INTERFACE IA AS "OtherHolder" EXPANDS Holder
               USING Elem2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE Impl.
       01 RB USAGE OBJECT REFERENCE IB.
       01 RA USAGE OBJECT REFERENCE IA.
       01 E USAGE OBJECT REFERENCE Elem.
       PROCEDURE DIVISION.
           INVOKE Impl "New" RETURNING O
           SET RB TO O
           INVOKE RB "Say" USING E
           SET RA TO NULL
           IF RA = NULL
               DISPLAY "OTHER NULL"
           END-IF
           STOP RUN.
       END PROGRAM MAINP.
