      *>--- conformance-case
      *> id: any-length-returning-item-of-length-zero
      *> rules: [2002-GR-13.16.2.3-1, 2014-GR-13.18.2.3-1,
      *>    GR-13.18.2.4-1, 2002-SR-8.4.2.4.2-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:13.16.2.3 GR1 (§2014:13.18.2.3 GR1, §2023:13.18.2.4 GR1):
      *> the subject of an ANY LENGTH clause is "a zero-length item when
      *> the corresponding argument or returning item of the activating
      *> runtime element is a zero-length item", else it has the length
      *> of that item.
      *> The first program passes BY CONTENT a group that holds only a
      *> table with N occurrences, so the ANY LENGTH item P of the
      *> contained program has the length N. P is the returning item of
      *> its INVOKE statement, and the returning item R of the method is
      *> described with the ANY LENGTH clause too, as §2002:14.7.2.2
      *> asks (§2014:14.8.2.2, §2023:14.8.3.3).
      *> With N = 0 the item R is a zero-length item, with N = 3 it has
      *> three positions. A compiler that takes the one position of the
      *> PICTURE clause displays 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALRETZ.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS ALRETZK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 0.
       01  G.
           05  C PIC X OCCURS 0 TO 5 TIMES DEPENDING ON N.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "ALRETZ2" USING BY CONTENT G
           MOVE 3 TO N
           MOVE "ABC" TO G
           CALL "ALRETZ2" USING BY CONTENT G
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALRETZ2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  OBJ USAGE OBJECT REFERENCE ALRETZK.
       LINKAGE SECTION.
       01  P PIC X ANY LENGTH.
       PROCEDURE DIVISION USING P.
       MAIN-2.
           INVOKE ALRETZK "NEW" RETURNING OBJ
           INVOKE OBJ "FILL" RETURNING P
           DISPLAY "BACK [" P "]"
           GOBACK.
       END PROGRAM ALRETZ2.
       END PROGRAM ALRETZ.
       IDENTIFICATION DIVISION.
       CLASS-ID. ALRETZK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. FILL.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  E PIC Z9.
       LINKAGE SECTION.
       01  R PIC X ANY LENGTH.
       PROCEDURE DIVISION RETURNING R.
           MOVE FUNCTION LENGTH(R) TO E
           DISPLAY "LENGTH" E
           MOVE ALL "Q" TO R.
       END METHOD FILL.
       END OBJECT.
       END CLASS ALRETZK.
