      *>--- conformance-case
      *> id: pb5580_multiple_inheritance
      *> rules: [2002-FMT-11.2.1, 2002-GR-11.2.3-2, 2002-GR-11.2.3-4,
      *>     2002-GR-11.6.3-2, 2002-SR-8.4.2.8.2-4, 2002-GR-8.4.2.8.3-4,
      *>     2002-SR-11.3.2-2, GR-11.3.4-4, 2014-DOC-A.4.9-1,
      *>    2014-GR-8.4.2.8.3-4, 2014-SR-8.4.2.8.2-4, 2014-SR-11.3.2-7,
      *>    2014-GR-11.3.3-2, 2014-GR-11.3.3-4, 2014-SR-11.3.2-2,
      *>    2014-SR-11.3.2-6, 2014-GR-11.3-p1, 2014-GR-9.3.9-p1,
      *>    2002-GR-11.2-p1, 2002-GR-11.6-p1, 2002-FMT-10.5.1,
      *>    2014-FMT-10.6.1, 2002-SR-11.2.2-6, 2002-GR-9.3.9-p1,
      *>    2002-SR-11.2.2-8]
      *> accept: [2002, 2014]
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> kb/Work PB5580 - multiple class inheritance (mandatory at 2002:
      *> section 3.1 makes only the communication facility optional).
      *> P58D INHERITS FROM P58B P58C; P58B and P58C both inherit P58A.
      *> Each expected line is derived from the 2002 text:
      *> SHOW A/B/C AAAA/BBBB/CCCC - section 9.3.9 "The subclass has all
      *>   the methods defined for the inherited class definition or
      *>   definitions" and all their data: SETA/SETB/SETC store into
      *>   the P58A, P58B and P58C data of the one P58D object.
      *> C GETC CCCC / C GETA AAAA - 11.2.3 GR4 "only one copy of the
      *>   data for that class is added": P58A reached through P58B
      *>   (SETA) and through P58C (GETA) is ONE copy, so AAAA, not ----.
      *> C SEES P58D CCCC - P58C's CWHO runs on a P58D: 8.4.2.8.3 GR2,
      *>   SELF resolves against the runtime class, so WHO is P58D's
      *>   override (11.6.3 GR2) even from P58C's inherited method.
      *> A WHO P58D / U GETC CCCC - the object referenced through the
      *>   superclass P58A and through a universal reference is the same
      *>   P58D object (9.3.5: the class of the actual object binds).
      *> SUPER P58B WHO P58B - 8.4.2.8.3 GR4 "the search for the method
      *>   shall include only those methods defined for class-name-1"
      *>   (8.4.2.8.2 SR4: P58B is in the INHERITS clause).
      *> C SEES P58D CCCC (second) - P58C OF SUPER "CWHO".
      *> D GETC CCCC / D2 GETC ZZZZ - each instance object has its own
      *>   copy of inherited data (9.3.9).
      *> P58D BUMP 0001, 0002 / P58C BUMP 0001 / S BUMP 0003 - the
      *>   factory data FC of P58C, inherited by P58D's factory, is
      *>   "distinct from the copy belonging to a factory object of an
      *>   inherited class" (9.3.9); S is P58D's factory through the
      *>   interface P58I it IMPLEMENTS with the BUMP it inherits from
      *>   its SECOND superclass (11.3.2 SR2: inherited methods are in
      *>   the factory interface).
      *> A TAG FINAL - P58A's FINAL TAG reaches P58D through both
      *>   P58B and P58C: 11.2.2 SR6, second sentence, "it may be
      *>   specified with the FINAL clause".
      *> Fails if the second superclass's methods or data are missing,
      *> if P58A's data is doubled, if SELF in an inherited method does
      *> not dispatch to P58D, if a qualified SUPER searches the wrong
      *> class, or if the factory data is shared.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5580M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P58A
           CLASS P58C
           CLASS P58D
           INTERFACE P58I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D  USAGE OBJECT REFERENCE P58D.
       01 D2 USAGE OBJECT REFERENCE P58D.
       01 C  USAGE OBJECT REFERENCE P58C.
       01 A  USAGE OBJECT REFERENCE P58A.
       01 U  USAGE OBJECT REFERENCE.
       01 S  USAGE OBJECT REFERENCE P58I.
       01 X  PIC X(4).
       01 N  PIC 9(4).
       01  N-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE P58D "NEW" RETURNING D.
           INVOKE D "SETA" USING "AAAA".
           INVOKE D "SETB" USING "BBBB".
           INVOKE D "SETC" USING "CCCC".
           INVOKE D "SHOW".
           SET C TO D.
           INVOKE C "GETC" RETURNING X.
           DISPLAY "C GETC " X.
           INVOKE C "GETA" RETURNING X.
           DISPLAY "C GETA " X.
           INVOKE C "CWHO".
           SET A TO D.
           INVOKE A "WHO" RETURNING X.
           DISPLAY "A WHO " X.
           SET U TO D.
           INVOKE U "GETC" RETURNING X.
           DISPLAY "U GETC " X.
           INVOKE D "WHO2".
           INVOKE P58D "NEW" RETURNING D2.
           INVOKE D2 "SETC" USING "ZZZZ".
           INVOKE D "GETC" RETURNING X.
           DISPLAY "D GETC " X.
           INVOKE D2 "GETC" RETURNING X.
           DISPLAY "D2 GETC " X.
           INVOKE P58D "BUMP" RETURNING N.
           MOVE N TO N-E
           DISPLAY "P58D BUMP " N-E.
           INVOKE P58D "BUMP" RETURNING N.
           MOVE N TO N-E
           DISPLAY "P58D BUMP " N-E.
           INVOKE P58C "BUMP" RETURNING N.
           MOVE N TO N-E
           DISPLAY "P58C BUMP " N-E.
           SET S TO P58D.
           INVOKE S "BUMP" RETURNING N.
           MOVE N TO N-E
           DISPLAY "S BUMP " N-E.
           INVOKE D "TAG".
           STOP RUN.
       END PROGRAM PB5580M.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. P58I.
       PROCEDURE DIVISION.
       METHOD-ID. BUMP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9(4).
       PROCEDURE DIVISION RETURNING R.
       END METHOD BUMP.
       END INTERFACE P58I.

       IDENTIFICATION DIVISION.
       CLASS-ID. P58A INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V PIC X(4) VALUE "----".
       PROCEDURE DIVISION.
       METHOD-ID. SETA.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC X(4).
       PROCEDURE DIVISION USING P.
           MOVE P TO V.
       END METHOD SETA.
       METHOD-ID. GETA.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(4).
       PROCEDURE DIVISION RETURNING R.
           MOVE V TO R.
       END METHOD GETA.
       METHOD-ID. WHO.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(4).
       PROCEDURE DIVISION RETURNING R.
           MOVE "P58A" TO R.
       END METHOD WHO.
       METHOD-ID. TAG FINAL.
       PROCEDURE DIVISION.
           DISPLAY "A TAG FINAL".
       END METHOD TAG.
       END OBJECT.
       END CLASS P58A.

       IDENTIFICATION DIVISION.
       CLASS-ID. P58B INHERITS FROM P58A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P58A.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V PIC X(4) VALUE "----".
       PROCEDURE DIVISION.
       METHOD-ID. SETB.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC X(4).
       PROCEDURE DIVISION USING P.
           MOVE P TO V.
       END METHOD SETB.
       METHOD-ID. GETB.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(4).
       PROCEDURE DIVISION RETURNING R.
           MOVE V TO R.
       END METHOD GETB.
       METHOD-ID. WHO OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(4).
       PROCEDURE DIVISION RETURNING R.
           MOVE "P58B" TO R.
       END METHOD WHO.
       END OBJECT.
       END CLASS P58B.

       IDENTIFICATION DIVISION.
       CLASS-ID. P58C INHERITS FROM P58A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P58A.
       IDENTIFICATION DIVISION.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FC PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       METHOD-ID. BUMP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9(4).
       PROCEDURE DIVISION RETURNING R.
           ADD 1 TO FC.
           MOVE FC TO R.
       END METHOD BUMP.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V PIC X(4) VALUE "----".
       PROCEDURE DIVISION.
       METHOD-ID. SETC.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC X(4).
       PROCEDURE DIVISION USING P.
           MOVE P TO V.
       END METHOD SETC.
       METHOD-ID. GETC.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(4).
       PROCEDURE DIVISION RETURNING R.
           MOVE V TO R.
       END METHOD GETC.
       METHOD-ID. CWHO.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 W PIC X(4).
       PROCEDURE DIVISION.
           INVOKE SELF "WHO" RETURNING W.
           DISPLAY "C SEES " W " " V.
       END METHOD CWHO.
       END OBJECT.
       END CLASS P58C.

       IDENTIFICATION DIVISION.
       CLASS-ID. P58D INHERITS FROM P58B P58C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P58B
           CLASS P58C
           INTERFACE P58I.
       IDENTIFICATION DIVISION.
       FACTORY. IMPLEMENTS P58I.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. WHO OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(4).
       PROCEDURE DIVISION RETURNING R.
           MOVE "P58D" TO R.
       END METHOD WHO.
       METHOD-ID. SHOW.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 T PIC X(4).
       PROCEDURE DIVISION.
           INVOKE SELF "GETA" RETURNING T.
           DISPLAY "SHOW A " T.
           INVOKE SELF "GETB" RETURNING T.
           DISPLAY "SHOW B " T.
           INVOKE SELF "GETC" RETURNING T.
           DISPLAY "SHOW C " T.
       END METHOD SHOW.
       METHOD-ID. WHO2.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 T PIC X(4).
       PROCEDURE DIVISION.
           INVOKE P58B OF SUPER "WHO" RETURNING T.
           DISPLAY "SUPER P58B WHO " T.
           INVOKE P58C OF SUPER "CWHO".
       END METHOD WHO2.
       END OBJECT.
       END CLASS P58D.
