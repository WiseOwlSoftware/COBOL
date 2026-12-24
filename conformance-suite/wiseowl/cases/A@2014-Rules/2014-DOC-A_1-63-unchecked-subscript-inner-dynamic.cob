      *>--- conformance-case
      *> id: 2014-DOC-A_1-63-unchecked-subscript-inner-dynamic
      *> rules: [2014-DOC-A.1-63, DOC-A.1-70]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.2 GR5 leaves the outcome of a fatal
      *> condition whose checking is off to the implementor;
      *> D-FATAL-UNCHECKED (docs/conformance section 3) states it.
      *> EC-BOUND-SUBSCRIPT, a dynamic-capacity table inside an
      *>   occurrence of a fixed table that is out of range (0 or 4),
      *>   and an occurrence 0 of the dynamic table itself. An item of
      *>   it has the value of a new occurrence, a store is lost, and
      *>   an argument passed BY REFERENCE is an area of that value
      *>   that no item of the program shares: the called element
      *>   reads its own stores there (kb/Work PB8251). R1 is held as
      *>   typed items, R2, whose address the program takes, as its
      *>   characters.
       IDENTIFICATION DIVISION.
       CLASS-ID. A63IC.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 C PIC X(2).
       01 N PIC 9(2).
       01 G.
          05 G1 PIC X(2).
          05 G2 PIC 9(2).
       PROCEDURE DIVISION USING C N G.
       MAIN-P.
           DISPLAY "   IN [" C "][" N "][" G "]" WITH NO ADVANCING.
           MOVE "zz" TO C. MOVE 9 TO N. MOVE "gg" TO G1.
           DISPLAY " THEN [" C "][" N "][" G "]".
       END METHOD M1.
       END FACTORY.
       END CLASS A63IC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A63IN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS A63IC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC S9(4).
       01 J PIC S9(4).
       01 P USAGE POINTER.
       01 R1.
          05 A OCCURS 3.
             10 X PIC X(2) VALUE "xx".
             10 T OCCURS DYNAMIC FROM 2 TO 9 INITIALIZED.
                15 G.
                   20 C PIC X(2) VALUE "dd".
                   20 N PIC 9(2) VALUE 12.
       01 R2.
          05 A OCCURS 3.
             10 X PIC X(2) VALUE "xx".
             10 T OCCURS DYNAMIC FROM 2 TO 9 INITIALIZED.
                15 G.
                   20 C PIC X(2) VALUE "dd".
                   20 N PIC 9(2) VALUE 12.
       PROCEDURE DIVISION.
       MAIN-P.
           SET P TO ADDRESS OF R2.
           MOVE 0 TO I. MOVE 1 TO J. PERFORM SHOW.
           MOVE 4 TO I. MOVE 2 TO J. PERFORM SHOW.
           MOVE 2 TO I. MOVE 0 TO J. PERFORM SHOW.
           STOP RUN.
       SHOW.
           DISPLAY I " " J.
           DISPLAY "R1 [" C OF R1 (I J) "][" N OF R1 (I J) "]".
           MOVE "##" TO C OF R1 (I J).
           ADD 1 TO N OF R1 (I J).
           CALL "A63INS" USING BY REFERENCE C OF R1 (I J)
              N OF R1 (I J) G OF R1 (I J).
           INVOKE A63IC "M1" USING BY REFERENCE C OF R1 (I J)
              N OF R1 (I J) G OF R1 (I J).
           CALL "A63INS" USING BY CONTENT C OF R1 (I J)
              N OF R1 (I J) G OF R1 (I J).
           INVOKE A63IC "M1" USING BY CONTENT C OF R1 (I J)
              N OF R1 (I J) G OF R1 (I J).
           DISPLAY "   " X OF R1 (1) C OF R1 (1 1) N OF R1 (1 1)
              C OF R1 (3 2) N OF R1 (3 2).
           DISPLAY "R2 [" C OF R2 (I J) "][" N OF R2 (I J) "]".
           MOVE "##" TO C OF R2 (I J).
           ADD 1 TO N OF R2 (I J).
           CALL "A63INS" USING BY REFERENCE C OF R2 (I J)
              N OF R2 (I J) G OF R2 (I J).
           INVOKE A63IC "M1" USING BY REFERENCE C OF R2 (I J)
              N OF R2 (I J) G OF R2 (I J).
           CALL "A63INS" USING BY CONTENT C OF R2 (I J)
              N OF R2 (I J) G OF R2 (I J).
           INVOKE A63IC "M1" USING BY CONTENT C OF R2 (I J)
              N OF R2 (I J) G OF R2 (I J).
           DISPLAY "   " X OF R2 (1) C OF R2 (1 1) N OF R2 (1 1)
              C OF R2 (3 2) N OF R2 (3 2).
       END PROGRAM A63IN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A63INS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 C PIC X(2).
       01 N PIC 9(2).
       01 G.
          05 G1 PIC X(2).
          05 G2 PIC 9(2).
       PROCEDURE DIVISION USING C N G.
       MAIN-P.
           DISPLAY "   IN [" C "][" N "][" G "]" WITH NO ADVANCING.
           MOVE "zz" TO C. MOVE 9 TO N. MOVE "gg" TO G1.
           DISPLAY " THEN [" C "][" N "][" G "]".
           GOBACK.
       END PROGRAM A63INS.
