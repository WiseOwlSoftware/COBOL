      *>--- conformance-case
      *> id: 2014-DOC-A_1-63-unchecked-subscript-group
      *> rules: [2002-DOC-B.1-51, 2014-DOC-A.1-63, DOC-A.1-70]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.2 rule 5: with checking off, whether execution
      *> goes on and what the receiving operands hold are the
      *> implementor's. docs/conformance section 3, D-FATAL-UNCHECKED,
      *> states it, and the lines below are what it states.
      *> EC-BOUND-SUBSCRIPT, an occurrence that is a group, in a
      *>   record not held as characters. The group has a table, a
      *>   national and a boolean item inside it. The occurrence is
      *>   the empty value: DISPLAY shows no character, MOVE gives
      *>   spaces, it is equal to spaces, and a store into the group
      *>   or into an item of it is lost (kb/Work PB8256).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A63SG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC S99.
       01 RG.
          05 GG OCCURS 2.
             10 GA PIC X(2).
             10 GI PIC X OCCURS 3.
             10 GS OCCURS 2.
                15 GSA PIC X.
                15 GSB PIC X OCCURS 2.
             10 GD PIC N(2).
             10 GB PIC 1(2).
       01 SV PIC X(17).
       01 X PIC X(8).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE ALL "a" TO GG (1).
           MOVE ALL "b" TO GG (2).
           MOVE GG (1) TO SV.
           PERFORM TRY VARYING I FROM -1 BY 1 UNTIL I > 4.
           MOVE 9 TO I.
           MOVE GG (I) TO GG (1).
           DISPLAY "FIRST [" GA (1) GI (1, 3) GSB (1, 2, 2) "]".
           STOP RUN.
       TRY.
           IF I = 1 OR 2
             CONTINUE
           ELSE
             MOVE ALL "z" TO X
             MOVE GG (I) TO X
             DISPLAY I " [" GG (I) "] [" X "]" WITH NO ADVANCING
             IF GG (I) = SPACES DISPLAY " EQUAL" WITH NO ADVANCING
             END-IF
             MOVE ALL "#" TO GG (I)
             MOVE GG (1) TO GG (I)
             MOVE "##" TO GI (I, 2) GS (I, 1) GSB (I, 2, 1)
             STRING "#" DELIMITED BY SIZE INTO GG (I)
               ON OVERFLOW DISPLAY " OVERFLOW" WITH NO ADVANCING
             END-STRING
             INSPECT GG (I) REPLACING CHARACTERS BY "#"
             MOVE ALL "z" TO X
             MOVE GG (I) TO X
             DISPLAY " THEN [" X "]"
             IF GG (1) NOT = SV OR GG (2) = SV
               DISPLAY "TABLE CHANGED"
             END-IF
           END-IF.
