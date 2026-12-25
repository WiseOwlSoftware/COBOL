      *>--- conformance-case
      *> id: oo-any-length-occurs-depending
      *> rules: [GR-13.18.2.4-1, 2014-SR-14.8.1.2.2-L2.2,
      *>    SR-13.18.2.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> ISO §2023:13.18.2.4 GR1 for a METHOD's ANY LENGTH formal
      *> INVOKEd BY CONTENT with an occurs-depending group: the record
      *> is "a data item of the same category, usage, and length as the
      *> argument" (§2023:14.2.3 GR9), the group's length at the
      *> reference only that part of the table area its DEPENDING item
      *> names (§2023:13.18.2.4 GR1, §2023:13.18.38.4 GR8, §2023:14.8.2.2).
      *> N = 0 gives the zero-length item, N = 3 three positions; either
      *> fails if the formal takes one position (its PICTURE X) or five.
      *> The method's stores reach only its record: G is unchanged.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALOOMAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS ALOOCLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE ALOOCLS.
       01 N PIC 9 VALUE 0.
       01 G.
          05 C PIC X OCCURS 0 TO 5 TIMES DEPENDING ON N.
       PROCEDURE DIVISION.
           INVOKE ALOOCLS "NEW" RETURNING OBJ
           INVOKE OBJ "SHOW" USING BY CONTENT G
           MOVE 5 TO N
           MOVE "ABCDE" TO G
           MOVE 3 TO N
           INVOKE OBJ "SHOW" USING BY CONTENT G
           MOVE 5 TO N
           DISPLAY "G=" G
           STOP RUN.
       END PROGRAM ALOOMAIN.
       IDENTIFICATION DIVISION.
       CLASS-ID. ALOOCLS INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SHOW.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 E PIC Z9.
       LINKAGE SECTION.
       01 L PIC X ANY LENGTH.
       PROCEDURE DIVISION USING L.
           MOVE FUNCTION LENGTH(L) TO E
           DISPLAY "LEN=" E " [" L "]"
           MOVE ALL "Q" TO L.
       END METHOD SHOW.
       END OBJECT.
       END CLASS ALOOCLS.
