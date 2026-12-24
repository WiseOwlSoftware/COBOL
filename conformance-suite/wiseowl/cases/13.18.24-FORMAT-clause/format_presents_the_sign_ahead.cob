      *>--- conformance-case
      *> id: format_presents_the_sign_ahead
      *> rules: [GR-13.18.24.4-4, GR-13.18.24.4-6, GR-13.18.24.4-8,
      *>    2002-GR-13.16.22.3-4, 2002-GR-13.16.22.3-6,
      *>    2002-GR-13.16.22.3-8, 2014-GR-13.18.24.3-4,
      *>    2014-GR-13.18.24.3-6, 2014-GR-13.18.24.3-8]
      *> accept: {from: 2002}
      *> requires: [A.3-15, A.3-16, A.3-22, A.3-23, A.4.8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.24.4 GR8: each item selected is formatted "for
      *> output in external media format. Output formatting does not
      *> appear in the record area. Signs are presented as SIGN IS
      *> LEADING SEPARATE". GR4: CHARACTER selects a numeric item of
      *> usage display. GR6: NUMERIC selects a numeric item of another
      *> usage. None of the items has a separate sign of its own.
      *> The files are read again with no FORMAT clause, so what stands
      *> on the medium is seen, and each sign is looked for: the last
      *> sign before the digits of an item is the sign of that item.
      *> NOT PORTABLE: GR10 leaves the representation to the
      *> implementor, and "This representation may be the same as
      *> internal representation". This test pins WiseOwl's choice
      *> (docs/conformance/7/DOC-A.1-84.md): a selected number is its
      *> sign and its digits as text.
      *> §2014:13.18.24.3 and §2002:13.16.22.3 GR4, GR6 and GR8 are the
      *> same rules in the same words.
      *> Fails if an item is not selected, if its sign is not a
      *> character ahead of the digits, or if the text for the medium
      *> is left in the record area.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FMTSIGN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT C ASSIGN TO "fmtsgnc.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT CB ASSIGN TO "fmtsgnc.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT N ASSIGN TO "fmtsgnn.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT NB ASSIGN TO "fmtsgnn.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  C RECORD IS VARYING IN SIZE FROM 1 TO 80 CHARACTERS
           FORMAT CHARACTER DATA.
       01  C-REC.
           05  C-NEG PIC S9(3).
           05  C-POS PIC S9(3).
       FD  CB RECORD IS VARYING IN SIZE FROM 1 TO 80 CHARACTERS.
       01  CB-REC PIC X(80).
       FD  N RECORD IS VARYING IN SIZE FROM 1 TO 80 CHARACTERS
           FORMAT NUMERIC DATA.
       01  N-REC.
           05  N-NEG  PIC S9(3) BINARY.
           05  N-POS  PIC S9(5) PACKED-DECIMAL.
           05  N-NEG2 PIC S9(5) PACKED-DECIMAL.
       FD  NB RECORD IS VARYING IN SIZE FROM 1 TO 80 CHARACTERS.
       01  NB-REC PIC X(80).
       WORKING-STORAGE SECTION.
       01  M     PIC X(80).
       01  S     PIC X.
       01  D     PIC X(2).
       01  I     PIC 99.
       01  FOUND PIC X.
       01  SEEN  PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT C N.
           MOVE -12 TO C-NEG.
           MOVE 34 TO C-POS.
           WRITE C-REC.
           IF C-NEG = -12 AND C-POS = 34
               DISPLAY "RECORD AREA AS IT WAS"
           ELSE
               DISPLAY "RECORD AREA CHANGED"
           END-IF.
           MOVE -56 TO N-NEG.
           MOVE 78 TO N-POS.
           MOVE -91 TO N-NEG2.
           WRITE N-REC.
           IF N-NEG = -56 AND N-POS = 78 AND N-NEG2 = -91
               DISPLAY "RECORD AREA AS IT WAS"
           ELSE
               DISPLAY "RECORD AREA CHANGED"
           END-IF.
           CLOSE C N.
           MOVE SPACES TO CB-REC.
           OPEN INPUT CB.
           READ CB AT END DISPLAY "NO RECORD" END-READ.
           MOVE CB-REC TO M.
           CLOSE CB.
           MOVE "-" TO S.
           MOVE "12" TO D.
           PERFORM LOOK-P.
           MOVE "+" TO S.
           MOVE "34" TO D.
           PERFORM LOOK-P.
           MOVE SPACES TO NB-REC.
           OPEN INPUT NB.
           READ NB AT END DISPLAY "NO RECORD" END-READ.
           MOVE NB-REC TO M.
           CLOSE NB.
           MOVE "-" TO S.
           MOVE "56" TO D.
           PERFORM LOOK-P.
           MOVE "+" TO S.
           MOVE "78" TO D.
           PERFORM LOOK-P.
           MOVE "-" TO S.
           MOVE "91" TO D.
           PERFORM LOOK-P.
           STOP RUN.
       LOOK-P.
           MOVE "N" TO SEEN FOUND.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 79
               IF M (I:1) = "-" OR M (I:1) = "+"
                   IF M (I:1) = S
                       MOVE "Y" TO SEEN
                   ELSE
                       MOVE "N" TO SEEN
                   END-IF
               END-IF
               IF M (I:2) = D AND SEEN = "Y"
                   MOVE "Y" TO FOUND
               END-IF
           END-PERFORM.
           IF FOUND = "Y"
               DISPLAY S " IS AHEAD OF " D
           ELSE
               DISPLAY S " IS NOT AHEAD OF " D
           END-IF.
