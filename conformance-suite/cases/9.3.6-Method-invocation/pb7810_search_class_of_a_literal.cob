      *>--- conformance-case
      *> id: pb7810_search_class_of_a_literal
      *> rules: [2014-GR-9.3.6-L4.1, GR-9.3.6-L4.1,
      *>    2014-GR-9.3.6-p8, GR-9.3.6-p8]
      *> accept: {from: 2014}
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> kb/Work PB7810 - an argument passed by content is an exact
      *> match only when it and the parameter "are the same class
      *> and category" (§2014:9.3.6, §2023:9.3.6). Q41E has M with
      *> a PIC X(4) formal (E-M) and Q41G has M with a group formal
      *> of 4 characters (G-M); Q41EG inherits Q41E then Q41G,
      *> Q41GE the reverse.
      *> "ABCD" is alphanumeric, as both formals are, and
      *> "equivalent to a data item with no PICTURE clause and a
      *> VALUE clause that specifies that literal". That item is an
      *> elementary one, for which "A PICTURE clause is implied":
      *> PICTURE X(4) (§2023:13.16.3 SR9), so the method of Q41E is
      *> the exact match in either order: E-M twice.
      *> B"1010" has the implied picture 1(4), and is of class
      *> boolean: it is an exact match of neither, both match (it
      *> could be moved to each), and step 4 takes the first in the
      *> order of the INHERITS clause: E-M, then G-M. The numeric
      *> literal 1234 is of class numeric with the implied picture
      *> 9999, and binds the same two. Both differ from the formal of
      *> Q41E in the class and in the PICTURE, and from the group in
      *> the class and in having a PICTURE. A search that takes a
      *> literal for an item with no PICTURE clause, as a group is,
      *> binds G-M for "ABCD", and one that does not compare the class
      *> either binds G-M for all three in both orders.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. Q41MN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Q41EG
           CLASS Q41GE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  EG USAGE OBJECT REFERENCE Q41EG.
       01  GE USAGE OBJECT REFERENCE Q41GE.
       PROCEDURE DIVISION.
           INVOKE Q41EG "NEW" RETURNING EG
           INVOKE Q41GE "NEW" RETURNING GE
           INVOKE EG "M" USING BY CONTENT "ABCD"
           INVOKE GE "M" USING BY CONTENT "ABCD"
           INVOKE EG "M" USING BY CONTENT B"1010"
           INVOKE GE "M" USING BY CONTENT B"1010"
           INVOKE EG "M" USING BY CONTENT 1234
           INVOKE GE "M" USING BY CONTENT 1234
           STOP RUN.
       END PROGRAM Q41MN.
       IDENTIFICATION DIVISION.
       CLASS-ID. Q41E INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01  P PIC X(4).
       PROCEDURE DIVISION USING P.
           DISPLAY "E-M".
       END METHOD M.
       END OBJECT.
       END CLASS Q41E.
       IDENTIFICATION DIVISION.
       CLASS-ID. Q41G INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01  P.
           05  P1 PIC X(4).
       PROCEDURE DIVISION USING P.
           DISPLAY "G-M".
       END METHOD M.
       END OBJECT.
       END CLASS Q41G.
       IDENTIFICATION DIVISION.
       CLASS-ID. Q41EG INHERITS Q41E Q41G.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Q41E
           CLASS Q41G.
       END CLASS Q41EG.
       IDENTIFICATION DIVISION.
       CLASS-ID. Q41GE INHERITS Q41G Q41E.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Q41G
           CLASS Q41E.
       END CLASS Q41GE.
