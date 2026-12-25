      *>--- conformance-case
      *> id: any-length-with-the-symbols-n-and-1
      *> rules: [2002-GR-13.16.2.3-1, 2014-SR-13.18.2.2-1,
      *>    SR-13.18.2.3-1, 2014-GR-13.18.2.3-1, GR-13.18.2.4-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:13.18.2.2 SR1 (§2023:13.18.2.3 SR1): the character-string
      *> of an item with the ANY LENGTH clause is one instance of the
      *> symbol N, X or 1. The formal parameters here have N and 1.
      *> GR1b: the item is "treated as though there were n repetitions
      *> of the picture symbol", n being the length of the argument. The
      *> arguments have three national characters and four boolean
      *> positions.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALSYMN1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A-N PIC N(3) VALUE N"xyz".
       01  A-B PIC 1(4) VALUE B"1010".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "ALSYMN2" USING BY CONTENT A-N A-B
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALSYMN2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E PIC Z9.
       LINKAGE SECTION.
       01  F-N PIC N ANY LENGTH.
       01  F-B PIC 1 ANY LENGTH.
       PROCEDURE DIVISION USING F-N F-B.
       MAIN-2.
           MOVE FUNCTION LENGTH(F-N) TO E
           DISPLAY "NATIONAL" E
           MOVE FUNCTION LENGTH(F-B) TO E
           DISPLAY "BOOLEAN" E
           IF F-B = B"1010"
               DISPLAY "THE FOUR POSITIONS"
           ELSE
               DISPLAY "OTHER POSITIONS"
           END-IF
           GOBACK.
       END PROGRAM ALSYMN2.
       END PROGRAM ALSYMN1.
