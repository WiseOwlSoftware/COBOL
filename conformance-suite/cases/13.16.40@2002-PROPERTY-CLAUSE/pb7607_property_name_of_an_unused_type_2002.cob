      *>--- conformance-case
      *> id: pb7607_property_name_of_an_unused_type_2002
      *> rules: [2002-SR-13.16.40.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7607. §2002:13.16.40.2 SR3: the PROPERTY clause is
      *> for an elementary item whose name needs no qualification for
      *> uniqueness of reference. The legal side: T1 also declares an
      *> N, but no TYPE clause references T1, so N names one item
      *> (§2002:8.4.1.1 rule 4) and may be a property.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7607AM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB7607AC
           PROPERTY N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A USAGE OBJECT REFERENCE PB7607AC.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB7607AC "NEW" RETURNING A.
           INVOKE A "SHOW".
           DISPLAY N OF A.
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
       01 R2.
          05 N PIC 9 VALUE 7 PROPERTY.
       PROCEDURE DIVISION.
       METHOD-ID. SHOW.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY N.
       END METHOD SHOW.
       END OBJECT.
       END CLASS PB7607AC.
