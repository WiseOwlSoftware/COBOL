      *>--- conformance-case
      *> id: 2014-DOC-A_1-63-unchecked-subscript-address
      *> rules: [2002-DOC-B.1-51, 2014-DOC-A.1-63, DOC-A.1-70]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.2 GR5 leaves the outcome of a fatal
      *> condition whose checking is off to the implementor;
      *> D-FATAL-UNCHECKED (docs/conformance section 3) states it.
      *> EC-BOUND-SUBSCRIPT, ADDRESS OF an occurrence out of range
      *>   and its use as an argument (kb/Work PB8251). It is no
      *>   storage, so its address is NULL, reference-modified or not,
      *>   which SET UP BY leaves NULL; the same item of a BASED
      *>   record is no different.
      *> A CALL passes BY REFERENCE an area that no item of the
      *>   caller shares: it holds spaces, and 0 for a numeric item, the
      *>   called program reads its own stores there and nothing in
      *>   the caller changes, and the address of the parameter is
      *>   not NULL. BY CONTENT passes the same values, and a value
      *>   that is returned into the occurrence is lost.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A63ADDR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC S9(4).
       01 K PIC 9.
       01 P USAGE POINTER.
       01 Q USAGE POINTER.
       01 G.
          05 BEF PIC X(3) VALUE "xyz".
          05 E OCCURS 3.
             10 X PIC X(2) VALUE "ab".
             10 D PIC 9(2) VALUE 12.
             10 C PIC S9(4) COMP VALUE 7.
          05 AFT PIC X(3) VALUE "uvw".
       01 M BASED.
          05 BEF PIC X(3) VALUE "xyz".
          05 E OCCURS 3.
             10 X PIC X(2) VALUE "ab".
             10 D PIC 9(2) VALUE 12.
             10 C PIC S9(4) COMP VALUE 7.
          05 AFT PIC X(3) VALUE "uvw".
       01 KEPT PIC X(24).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE G TO KEPT.
           ALLOCATE M. MOVE KEPT TO M.
           PERFORM VARYING K FROM 1 BY 1 UNTIL K > 5
              EVALUATE K
                 WHEN 1 MOVE 0 TO I
                 WHEN 2 MOVE 4 TO I
                 WHEN 3 MOVE -1 TO I
                 WHEN 4 MOVE 5 TO I
                 WHEN 5 MOVE 3 TO I
              END-EVALUATE
              PERFORM SHOW
           END-PERFORM.
           STOP RUN.
       SHOW.
           SET P TO ADDRESS OF X OF G (I).
           SET Q TO ADDRESS OF D OF M (I).
           IF P = NULL AND Q = NULL DISPLAY I " NULL"
           ELSE DISPLAY I " AN ADDRESS" END-IF.
           SET P TO ADDRESS OF X OF G (I) (2:1).
           SET Q TO ADDRESS OF D OF M (I) (2:1).
           IF P = NULL AND Q = NULL DISPLAY "      A PART NULL" END-IF.
           SET P TO ADDRESS OF X OF G (4) (2:1).
           IF P NOT = NULL DISPLAY "      G (4) AN ADDRESS" END-IF.
           SET P TO ADDRESS OF X OF G (I).
           SET P UP BY 2.
           IF P = NULL DISPLAY "      STILL NULL" END-IF.
           IF K = 5 EXIT PARAGRAPH END-IF.
           CALL "A63ADDRC" USING BY REFERENCE X OF G (I) D OF G (I)
              C OF G (I) X OF G (I) RETURNING D OF M (I).
           CALL "A63ADDRC" USING BY CONTENT X OF M (I) D OF M (I)
              C OF M (I) X OF M (I) RETURNING D OF G (I).
           IF G NOT = KEPT OR M NOT = KEPT DISPLAY "CHANGED" END-IF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A63ADDRC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T USAGE POINTER.
       LINKAGE SECTION.
       01 A PIC X(2).
       01 D PIC 9(2).
       01 C PIC S9(4) COMP.
       01 B PIC X(2).
       01 V PIC 9(2).
       PROCEDURE DIVISION USING A D C B RETURNING V.
       MAIN-P.
           SET T TO ADDRESS OF A.
           IF T = NULL DISPLAY "      NULL PARAMETER" END-IF.
           DISPLAY "      [" A "][" D "][" C "][" B "]"
              WITH NO ADVANCING.
           MOVE "##" TO A. MOVE "$$" TO B. MOVE 99 TO D. MOVE 98 TO C.
           DISPLAY " THEN [" A "][" D "][" C "][" B "]".
           MOVE 55 TO V.
           GOBACK.
       END PROGRAM A63ADDRC.
       END PROGRAM A63ADDR.
