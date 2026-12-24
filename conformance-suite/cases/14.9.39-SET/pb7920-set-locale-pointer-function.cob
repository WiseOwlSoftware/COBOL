      *>--- conformance-case
      *> id: pb7920-set-locale-pointer-function
      *> rules: [SR-14.9.39.3-27]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> ISO §2023:14.9.39.3 SR27 (§2002:14.8.35.2 SR26):
      *> "Identifier-10 shall reference a data item of category
      *> data-pointer." A function whose returning item is a
      *> data-pointer references one, with and without the word
      *> FUNCTION. Each SET LOCALE names the locale the SET statement
      *> before it saved, so none raises an exception and each line
      *> prints.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB7920FL.
       DATA DIVISION.
       LINKAGE SECTION.
       01  A USAGE POINTER.
       01  R USAGE POINTER.
       PROCEDURE DIVISION USING BY VALUE A RETURNING R.
           SET R TO A
           GOBACK.
       END FUNCTION PB7920FL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7920SL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB7920FL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  P USAGE POINTER.
       PROCEDURE DIVISION.
           SET P TO LOCALE LC_ALL
           SET LOCALE LC_ALL TO P
           DISPLAY "ITEM"
           SET LOCALE LC_ALL TO FUNCTION PB7920FL(P)
           DISPLAY "FUNCTION"
           SET LOCALE LC_ALL TO PB7920FL(P)
           DISPLAY "OMITTED"
           STOP RUN.
       END PROGRAM PB7920SL.
