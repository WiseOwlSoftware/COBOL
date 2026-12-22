      *>--- conformance-case
      *> id: pb7607-property-name-given-by-same-as-2002
      *> rules: [2002-SR-13.16.40.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7607. §2002:13.16.40.2 SR3: the PROPERTY clause is
      *> for an elementary item whose name needs no qualification for
      *> uniqueness of reference. U is described the SAME AS R1, so N
      *> is N OF R1 and N OF U.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7607AM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB7607AC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A USAGE OBJECT REFERENCE PB7607AC.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB7607AC "NEW" RETURNING A.
           CONTINUE.
           STOP RUN.
       END PROGRAM PB7607AM.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB7607AC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R1.
          05 M PIC X.
          05 N PIC 9 VALUE 7 PROPERTY.
       01 U SAME AS R1.
       PROCEDURE DIVISION.
       METHOD-ID. SHOW.
       PROCEDURE DIVISION.
       MAIN.
           CONTINUE.
       END METHOD SHOW.
       END OBJECT.
       END CLASS PB7607AC.
