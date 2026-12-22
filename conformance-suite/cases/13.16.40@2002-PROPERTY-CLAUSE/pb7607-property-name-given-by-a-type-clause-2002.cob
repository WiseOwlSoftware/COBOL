      *>--- conformance-case
      *> id: pb7607-property-name-given-by-a-type-clause-2002
      *> rules: [2002-SR-13.16.40.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7607. §2002:13.16.40.2 SR3: the PROPERTY clause is
      *> for an elementary item whose name needs no qualification for
      *> uniqueness of reference. U is described with TYPE T1, so N
      *> is also N OF U: only the names of a type declaration no TYPE
      *> clause references are left out (§2002:8.4.1.1 rule 4).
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
       01 T1 TYPEDEF.
          05 N PIC X.
       01 U TYPE T1.
       01 R2.
          05 N PIC 9 VALUE 7 PROPERTY.
       PROCEDURE DIVISION.
       METHOD-ID. SHOW.
       PROCEDURE DIVISION.
       MAIN.
           CONTINUE.
       END METHOD SHOW.
       END OBJECT.
       END CLASS PB7607AC.
