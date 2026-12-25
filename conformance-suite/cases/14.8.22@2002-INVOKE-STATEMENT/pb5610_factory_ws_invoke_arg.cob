      *>--- conformance-case
      *> id: pb5610_factory_ws_invoke_arg
      *> rules: [2002-SR-14.8.22.2-10, 2002-SR-14.8.22.2-14,
      *>    2014-SR-14.9.22.2-10, 2014-GR-14.9.22.3-6, SR-14.9.23.3-14, GR-14.9.23.4-6,
      *>    2002-GR-14.8.22.3-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> kb/Work PB5610 - a factory method INVOKEs a factory method with
      *> a bare numeric factory working-storage item (FD1).
      *> §2002:14.8.22.2 SR10: identifier-3 shall not reference a data
      *> item defined in the working-storage section of a factory or
      *> instance object, so the item cannot cross BY REFERENCE; a
      *> keyword-less argument is BY REFERENCE only when valid for
      *> being passed by reference (SR14 a), so it crosses BY CONTENT
      *> and the callee's ADD 1 is invisible to the caller. Each form
      *> below reaches the callee's formal profile through the type
      *> that declares it (the factory half): INVOKE SELF in a factory
      *> method, INVOKE SUPER to an inherited factory method, INVOKE
      *> class-name, and INVOKE through a FACTORY OF reference.
      *>   SELF   : FD1 stays 05
      *>   SUPER  : FD1 stays 05
      *>   class  : FD1 stays 05
      *>   FACTORY OF reference : FD1 stays 05
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5610M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P5610D.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE P5610D "FRUN".
           STOP RUN.
       END PROGRAM PB5610M.

       IDENTIFICATION DIVISION.
       CLASS-ID. P5610B INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. BBUMP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-N PIC 9(2).
       PROCEDURE DIVISION USING LK-N.
           ADD 1 TO LK-N.
       END METHOD BBUMP.
       END FACTORY.
       END CLASS P5610B.

       IDENTIFICATION DIVISION.
       CLASS-ID. P5610D INHERITS FROM P5610B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P5610B
           CLASS P5610D.
       IDENTIFICATION DIVISION.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FD1 PIC 9(2) VALUE 5.
       01 FREF USAGE OBJECT REFERENCE FACTORY OF P5610D.
       01  FD1-E PIC Z9.
       PROCEDURE DIVISION.
       METHOD-ID. FRUN.
       PROCEDURE DIVISION.
           INVOKE SELF "FBUMP" USING FD1.
           MOVE FD1 TO FD1-E
           DISPLAY "SELF FD1=" FD1-E.
           INVOKE SUPER "BBUMP" USING FD1.
           MOVE FD1 TO FD1-E
           DISPLAY "SUPER FD1=" FD1-E.
           INVOKE P5610D "FBUMP" USING FD1.
           MOVE FD1 TO FD1-E
           DISPLAY "CLASS FD1=" FD1-E.
           SET FREF TO P5610D.
           INVOKE FREF "FBUMP" USING FD1.
           MOVE FD1 TO FD1-E
           DISPLAY "FREF FD1=" FD1-E.
       END METHOD FRUN.
       METHOD-ID. FBUMP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-N PIC 9(2).
       PROCEDURE DIVISION USING LK-N.
           ADD 1 TO LK-N.
       END METHOD FBUMP.
       END FACTORY.
       END CLASS P5610D.
