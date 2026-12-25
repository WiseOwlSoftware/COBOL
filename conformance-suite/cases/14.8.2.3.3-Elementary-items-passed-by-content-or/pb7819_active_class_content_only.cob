      *>--- conformance-case
      *> id: pb7819_active_class_content_only
      *> rules: [GR-14.8.2.3.3-2, 2014-SR-14.8.1.2.2-2,
      *>    2002-SR-14.7.1.2.2-2,
      *>    2014-SR-14.8.1.2.1-4, GR-14.8.2.3.2-4, GR-9.3.6-L3.4,
      *>    GR-9.3.6-L4.2, 2014-GR-9.3.6-L3.4, 2014-GR-9.3.6-L4.2]
      *> accept: {from: 2002}
      *> requires: [A.4.12]
      *> source-format: fixed
      *>---
      *> kb/Work PB7819 - an argument described class-name ONLY, by
      *> content and by value, for a formal parameter described
      *> ACTIVE-CLASS.
      *> ISO 14.8.2.3.3, ACTIVE-CLASS paragraph, 2): "The method to be
      *> activated shall be invoked with an object-class-name or with an
      *> object reference described with an object-class-name and the
      *> ONLY phrase, and a SET statement shall be valid in the
      *> activating unit with the argument as the sending operand and an
      *> object reference described with that object-class-name and the
      *> ONLY phrase, where the presence or absence of the FACTORY
      *> phrase is the same as in the formal parameter, as the receiving
      *> operand" (14.8.1.2.2 of 2014, 14.7.1.2.2 of 2002).
      *> 9.3.6 of 2014 and 2023 binds the method: the argument evaluates
      *> to an object of the class specified in the invocation, or to
      *> its factory object (exact match, 2 d) and e)), and the SET of
      *> match rules 4 c) and 5 c) is the one quoted. 9.3.5 of 2002
      *> binds by the method-name alone.
      *> Derivation, one line of the invoked method for each step:
      *>  1 M by content, X the object itself: M SELF
      *>  2 M by content, Y another object of the class: M OTHER
      *>  3 the factory method CHK through the class-name: CHK OBJ
      *>  4 CHKF through the class-name, F the factory object: CHKF SELF
      *>  5 CHKF through F, described FACTORY OF ... ONLY: CHKF SELF
      *>  6 MV, whose formal parameter is BY VALUE: MV SELF
      *>  7 M, inherited, through a subclass described ONLY: M SELF
      *>  8 MF, whose formal parameter is FACTORY OF ACTIVE-CLASS: MF
      *>  9 M by reference, 14.8.2.3.2 rule 4 b): M SELF
      *> 10 M with NULL, a sender every SET of an object admits: M NULL
      *> 11 M with no phrase, a working-storage item, by reference:
      *>    M SELF
      *> A step whose invocation finds no method displays its number and
      *> EC-OO-METHOD.
       IDENTIFICATION DIVISION.
       CLASS-ID. Q7819K INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. CHK.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION USING P.
           IF P = NULL DISPLAY "CHK NULL"
           ELSE DISPLAY "CHK OBJ".
           GOBACK.
       END METHOD CHK.
       IDENTIFICATION DIVISION.
       METHOD-ID. CHKF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P USAGE OBJECT REFERENCE FACTORY OF ACTIVE-CLASS.
       PROCEDURE DIVISION USING P.
           IF P = SELF DISPLAY "CHKF SELF"
           ELSE DISPLAY "CHKF OTHER".
           GOBACK.
       END METHOD CHKF.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION USING P.
           IF P = NULL DISPLAY "M NULL"
           ELSE IF P = SELF DISPLAY "M SELF"
           ELSE DISPLAY "M OTHER".
           GOBACK.
       END METHOD M.
       IDENTIFICATION DIVISION.
       METHOD-ID. MF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P USAGE OBJECT REFERENCE FACTORY OF ACTIVE-CLASS.
       PROCEDURE DIVISION USING P.
           DISPLAY "MF".
           GOBACK.
       END METHOD MF.
       IDENTIFICATION DIVISION.
       METHOD-ID. MV.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION USING BY VALUE P.
           IF P = SELF DISPLAY "MV SELF"
           ELSE DISPLAY "MV OTHER".
           GOBACK.
       END METHOD MV.
       END OBJECT.
       END CLASS Q7819K.
       IDENTIFICATION DIVISION.
       CLASS-ID. Q7819S INHERITS Q7819K.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Q7819K.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. Z.
       PROCEDURE DIVISION.
           DISPLAY "Z".
           GOBACK.
       END METHOD Z.
       END OBJECT.
       END CLASS Q7819S.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. Q7819M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Q7819K
           CLASS Q7819S.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC Z9.
       01 X USAGE OBJECT REFERENCE Q7819K ONLY.
       01 Y USAGE OBJECT REFERENCE Q7819K ONLY.
       01 XS USAGE OBJECT REFERENCE Q7819S ONLY.
       01 F USAGE OBJECT REFERENCE FACTORY OF Q7819K ONLY.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-OO.
       D-P.
           DISPLAY N " " FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           >>TURN EC-OO CHECKING ON
           INVOKE Q7819K "NEW" RETURNING X
           INVOKE Q7819K "NEW" RETURNING Y
           INVOKE Q7819S "NEW" RETURNING XS
           SET F TO Q7819K.
           MOVE 1 TO N.
           INVOKE X "M" USING BY CONTENT X.
           MOVE 2 TO N.
           INVOKE X "M" USING BY CONTENT Y.
           MOVE 3 TO N.
           INVOKE Q7819K "CHK" USING BY CONTENT X.
           MOVE 4 TO N.
           INVOKE Q7819K "CHKF" USING BY CONTENT F.
           MOVE 5 TO N.
           INVOKE F "CHKF" USING BY CONTENT F.
           MOVE 6 TO N.
           INVOKE X "MV" USING BY VALUE X.
           MOVE 7 TO N.
           INVOKE XS "M" USING BY CONTENT XS.
           MOVE 8 TO N.
           INVOKE X "MF" USING BY CONTENT F.
           MOVE 9 TO N.
           INVOKE X "M" USING BY REFERENCE X.
           MOVE 10 TO N.
           INVOKE X "M" USING BY CONTENT NULL.
           MOVE 11 TO N.
           INVOKE X "M" USING X.
           STOP RUN.
       END PROGRAM Q7819M.
