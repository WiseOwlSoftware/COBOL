      *>--- conformance-case
      *> id: suite02_property_without_its_optional_words
      *> rules: [2002-FMT-13.16.40.1, 2014-FMT-13.18.42.1,
      *>    FMT-13.18.42.2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The general format of the PROPERTY clause, §2002:13.16.40.1,
      *> §2014:13.18.42.1 and §2023:13.18.42.2, underlines PROPERTY, NO,
      *> GET, SET and FINAL. WITH and IS are not underlined, so they may
      *> be left out: §2002:8.3.1.1.3.2 "uppercase words that are not
      *> underlined are called optional words and may be specified at
      *> the user's option with no effect on the semantics of the
      *> format". Each entry of the factory leaves out every such word
      *> it could have: NO GET, NO SET, FINAL alone, NO GET FINAL and NO
      *> SET FINAL. An item with a get property method is read through
      *> the property, one with a set property method is changed through
      *> it, and SHOW-SET displays the items that have no get method.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02PWO.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S02PWOC
           PROPERTY P-NG
           PROPERTY P-NS
           PROPERTY P-FI
           PROPERTY P-NGF
           PROPERTY P-NSF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "SET1" TO P-NG OF S02PWOC
           MOVE "SET2" TO P-FI OF S02PWOC
           MOVE "SET3" TO P-NGF OF S02PWOC
           MOVE P-NS OF S02PWOC TO E
           DISPLAY "NO SET " E
           MOVE P-FI OF S02PWOC TO E
           DISPLAY "FINAL " E
           MOVE P-NSF OF S02PWOC TO E
           DISPLAY "NO SET FINAL " E
           INVOKE S02PWOC "SHOW-SET"
           STOP RUN.
       END PROGRAM S02PWO.

       IDENTIFICATION DIVISION.
       CLASS-ID. S02PWOC.
       IDENTIFICATION DIVISION.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  P-NG  PIC X(4) VALUE "WAS1" PROPERTY NO GET.
       01  P-NS  PIC X(4) VALUE "GET1" PROPERTY NO SET.
       01  P-FI  PIC X(4) VALUE "WAS2" PROPERTY FINAL.
       01  P-NGF PIC X(4) VALUE "WAS3" PROPERTY NO GET FINAL.
       01  P-NSF PIC X(4) VALUE "GET2" PROPERTY NO SET FINAL.
       PROCEDURE DIVISION.
       METHOD-ID. SHOW-SET.
       PROCEDURE DIVISION.
       SHOW-P.
           DISPLAY "NO GET " P-NG
           DISPLAY "NO GET FINAL " P-NGF.
       END METHOD SHOW-SET.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       END OBJECT.
       END CLASS S02PWOC.
