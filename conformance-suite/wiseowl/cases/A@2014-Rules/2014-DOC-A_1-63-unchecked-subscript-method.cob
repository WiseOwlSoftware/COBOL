      *>--- conformance-case
      *> id: 2014-DOC-A_1-63-unchecked-subscript-method
      *> rules: [2002-DOC-B.1-51, 2014-DOC-A.1-63, DOC-A.1-70]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.2 GR5 leaves the outcome of a fatal
      *> condition whose checking is off to the implementor;
      *> D-FATAL-UNCHECKED (docs/conformance section 3) states it.
      *> EC-BOUND-SUBSCRIPT, an occurrence out of range that INVOKE
      *>   passes BY REFERENCE, in the two storage forms the caller
      *>   can have (kb/Work PB8251). The parameter is an area that no
      *>   item of the caller shares: it holds the empty value, spaces
      *>   or 0, the method reads its own stores there, and nothing in
      *>   the caller changes. A group parameter is spaces. An ANY LENGTH
      *>   parameter has the length of the item, BY REFERENCE and BY
      *>   CONTENT.
       IDENTIFICATION DIVISION.
       CLASS-ID. A63MC.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC X(2).
       01 D PIC 9(2).
       01 C PIC S9(4) COMP.
       01 N PIC N(2).
       01 E.
          05 F PIC X(3).
          05 H PIC X.
       PROCEDURE DIVISION USING A D C N E.
       MAIN-P.
           DISPLAY "IN [" A "][" D "][" C "][" N "][" F H "]".
           MOVE "##" TO A. MOVE 99 TO D. MOVE 98 TO C.
           MOVE N"zz" TO N. MOVE "hhh" TO F.
           DISPLAY "THEN [" A "][" D "][" C "][" N "][" F H "]".
       END METHOD M1.
       METHOD-ID. M2.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC X ANY LENGTH.
       PROCEDURE DIVISION USING A.
       MAIN-P.
           DISPLAY "ANY [" A "]" FUNCTION LENGTH (A)
              WITH NO ADVANCING.
           MOVE ALL "z" TO A.
           DISPLAY " THEN [" A "]".
       END METHOD M2.
       END FACTORY.
       END CLASS A63MC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A63METH.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS A63MC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC S9(4) VALUE 0.
       01 ALONE.
          05 T OCCURS 3.
             10 X PIC X(2) VALUE "ab".
             10 D PIC 9(2) VALUE 12.
             10 C PIC S9(4) COMP VALUE 7.
             10 N PIC N(2) VALUE N"mn".
             10 E.
                15 F PIC X(3) VALUE "efg".
                15 H PIC X VALUE "h".
       01 AGAIN.
          05 T OCCURS 3.
             10 X PIC X(2) VALUE "ab".
             10 D PIC 9(2) VALUE 12.
             10 C PIC S9(4) COMP VALUE 7.
             10 N PIC N(2) VALUE N"mn".
             10 E.
                15 F PIC X(3) VALUE "efg".
                15 H PIC X VALUE "h".
       01 AGAIN-R REDEFINES AGAIN PIC X(4).
       01 KEPT PIC X(42).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE ALONE TO KEPT.
           PERFORM SHOW VARYING I FROM 0 BY 4 UNTIL I > 4.
           MOVE 2 TO I. PERFORM SHOW.
           STOP RUN.
       SHOW.
           DISPLAY I.
           INVOKE A63MC "M1" USING X OF ALONE (I) D OF ALONE (I)
              C OF ALONE (I) N OF ALONE (I) E OF ALONE (I).
           INVOKE A63MC "M2" USING F OF ALONE (I).
           INVOKE A63MC "M2" USING BY CONTENT F OF ALONE (I).
           INVOKE A63MC "M2" USING BY CONTENT E OF ALONE (I).
           IF ALONE NOT = KEPT DISPLAY "ALONE CHANGED" END-IF.
           INVOKE A63MC "M1" USING X OF AGAIN (I) D OF AGAIN (I)
              C OF AGAIN (I) N OF AGAIN (I) E OF AGAIN (I).
           INVOKE A63MC "M2" USING F OF AGAIN (I).
           INVOKE A63MC "M2" USING BY CONTENT F OF AGAIN (I).
           INVOKE A63MC "M2" USING BY CONTENT E OF AGAIN (I).
           IF AGAIN NOT = KEPT DISPLAY "AGAIN CHANGED" END-IF.
