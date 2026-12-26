      *>--- conformance-case
      *> id: pb7958_expansion_is_its_externalized_name
      *> rules: [GR-9.3.12-p4, 2002-GR-9.3.12-p4, 2014-GR-9.3.12-p4,
      *>    2002-GR-9.3.1-p2, 2014-GR-9.3.1-p2, GR-9.3.1-p2,
      *>    2002-GR-9.3.12-p3, 2014-GR-9.3.12-p3, GR-9.3.12-p3]
      *> accept: {from: 2002}
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> kb/Work PB7958. "Within a run unit, two classes with the same
      *> externalized [object-]class-name that are created by
      *> expanding the same parameterized class with the same actual
      *> parameters are the same class instance. If two classes expand
      *> a parameterized class with different actual parameters, they
      *> are not the same class instance" (2002, 2014 and 2023
      *> 9.3.12). The externalized name is the literal of the
      *> specifier's AS phrase, else the word it declares (2023
      *> 12.3.8.4 GR2); the word belongs to one REPOSITORY paragraph.
      *> Each class has one factory object, whose CNT counts the calls
      *> of Bump: a counter that continues is one class, one that
      *> starts at 1 is another.
      *> M 1  IntBox of Elem.
      *> A 1  AltBox of Elem2.
      *> P 2  PairBox, the paragraph's second word for "IntBox".
      *> S 3  OtherLocal, SECOND's word for "IntBox", whose actual
      *>      parameter is the class "Elem" under the word E.
      *> B 1  AltBox in SECOND is "SecondAlt": MAINP has the word for
      *>      another.
      *> W 1  Elem2 in SECOND is "Third": a class definition has the
      *>      word.
      *> M 4  IntBox again, in MAINP.
      *> A 2  AltBox again, in MAINP.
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
       CLASS-ID. Box INHERITS BASE USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS T.
       IDENTIFICATION DIVISION.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. Bump AS "Bump".
       DATA DIVISION.
       LINKAGE SECTION.
       01 RES PIC X.
       PROCEDURE DIVISION RETURNING RES.
           ADD 1 TO CNT
           MOVE CNT TO RES
           GOBACK.
       END METHOD Bump.
       END FACTORY.
       END CLASS Box.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Elem
           CLASS Elem2
           CLASS Box
           CLASS IntBox EXPANDS Box USING Elem
           CLASS AltBox EXPANDS Box USING Elem2
           CLASS PairBox AS "IntBox" EXPANDS Box USING Elem.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC X.
       PROCEDURE DIVISION.
           INVOKE IntBox "Bump" RETURNING N
           DISPLAY "M " N
           INVOKE AltBox "Bump" RETURNING N
           DISPLAY "A " N
           INVOKE PairBox "Bump" RETURNING N
           DISPLAY "P " N
           CALL "SECOND"
           INVOKE IntBox "Bump" RETURNING N
           DISPLAY "M " N
           INVOKE AltBox "Bump" RETURNING N
           DISPLAY "A " N
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SECOND.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS E AS "Elem"
           CLASS Box
           CLASS OtherLocal AS "IntBox" EXPANDS Box
               USING E
           CLASS AltBox AS "SecondAlt" EXPANDS Box USING E
           CLASS Elem2 AS "Third" EXPANDS Box USING E.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC X.
       PROCEDURE DIVISION.
           INVOKE OtherLocal "Bump" RETURNING N
           DISPLAY "S " N
           INVOKE AltBox "Bump" RETURNING N
           DISPLAY "B " N
           INVOKE Elem2 "Bump" RETURNING N
           DISPLAY "W " N
           EXIT PROGRAM.
       END PROGRAM SECOND.
