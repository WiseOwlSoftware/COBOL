      *>--- conformance-case
      *> id: format_presents_the_sign_ahead
      *> rules: [GR-13.18.24.4-4, GR-13.18.24.4-6, GR-13.18.24.4-8,
      *>    2002-GR-13.16.22.3-4, 2002-GR-13.16.22.3-6,
      *>    2002-GR-13.16.22.3-8, 2014-GR-13.18.24.3-4,
      *>    2014-GR-13.18.24.3-6, 2014-GR-13.18.24.3-8,
      *>    2002-GR-9.1.1-p6, 2014-GR-9.1.1-p6, GR-9.1.1-p6,
      *>    GR-13.18.24.4-1, 2014-GR-13.18.24.3-1, 2002-GR-13.16.22.3-1,
      *>    GR-13.18.24.4-2, 2014-GR-13.18.24.3-2,
      *>    2002-GR-13.16.22.3-2, 2002-GR-13.16.22.3-3]
      *> accept: {from: 2002}
      *> requires: [A.1-84, A.3-15, A.3-16, A.3-23, A.4.8]
      *> source-format: fixed
      *>---
      *> §2023:13.18.24.4 GR8: each item selected is formatted "for
      *> output in external media format. Output formatting does not
      *> appear in the record area. Signs are presented as SIGN IS
      *> LEADING SEPARATE". GR4: CHARACTER selects a numeric item of
      *> usage display or national. GR6: NUMERIC selects a numeric
      *> item of another usage. None of the items has a separate sign
      *> of its own, and an item not selected is transferred as it is
      *> (GR7).
      *> C and N each share their record area with a file that is never
      *> opened, so a record stays available after its WRITE
      *> (§2023:14.9.51.4 GR4).
      *> The files are read again with no FORMAT clause, so what stands
      *> on the medium is seen, and each sign is looked for: the last
      *> sign before the digit of an item is the sign of that item.
      *> Each value has one digit other than 0, so neither the number
      *> of digits nor a decimal point matters.
      *> Not shown: the items that have no sign (alphabetic, alphanu-
      *> meric, boolean, national and unsigned numeric ones), since
      *> the rest of the representation is the implementor's and "may
      *> be the same as internal representation" (GR10).
      *> §2014:13.18.24.3 and §2002:13.16.22.3 GR4, GR6 and GR8 are the
      *> same rules in the same words. §2014:9.1.1 and §2002:9.1.1:
      *> "any translation required by the presence of a CODE-SET or
      *> FORMAT clause is accomplished" when a record goes to a
      *> physical unit.
      *> Fails if a signed item is not selected, if its sign is not a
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
           SELECT CX ASSIGN TO "fmtsgncx.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT NX ASSIGN TO "fmtsgnnx.dat"
               ORGANIZATION IS SEQUENTIAL.
       I-O-CONTROL.
           SAME RECORD AREA FOR C CX
           SAME RECORD AREA FOR N NX.
       DATA DIVISION.
       FILE SECTION.
       FD  C RECORD IS VARYING IN SIZE FROM 1 TO 80 CHARACTERS
           FORMAT CHARACTER DATA.
       01  C-REC.
           05  C-NEG PIC S9(3).
           05  C-POS PIC S9(3).
           05  C-NAT PIC S9(3) USAGE NATIONAL.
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
       FD  CX.
       01  CX-REC PIC X.
       FD  NX.
       01  NX-REC PIC X.
       WORKING-STORAGE SECTION.
       01  M     PIC X(80).
       01  S     PIC X.
       01  D     PIC X.
       01  I     PIC 99.
       01  FOUND PIC X.
       01  SEEN  PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT C N.
           MOVE -1 TO C-NEG.
           MOVE 2 TO C-POS.
           MOVE -3 TO C-NAT.
           WRITE C-REC.
           IF C-NEG = -1 AND C-POS = 2 AND C-NAT = -3
               DISPLAY "RECORD AREA AS IT WAS"
           ELSE
               DISPLAY "RECORD AREA CHANGED"
           END-IF.
           MOVE -5 TO N-NEG.
           MOVE 7 TO N-POS.
           MOVE -9 TO N-NEG2.
           WRITE N-REC.
           IF N-NEG = -5 AND N-POS = 7 AND N-NEG2 = -9
               DISPLAY "RECORD AREA AS IT WAS"
           ELSE
               DISPLAY "RECORD AREA CHANGED"
           END-IF.
           CLOSE C N.
           OPEN INPUT CB.
           READ CB INTO M AT END DISPLAY "NO RECORD" END-READ.
           CLOSE CB.
           MOVE "-" TO S.
           MOVE "1" TO D.
           PERFORM LOOK-P.
           MOVE "+" TO S.
           MOVE "2" TO D.
           PERFORM LOOK-P.
           MOVE "-" TO S.
           MOVE "3" TO D.
           PERFORM LOOK-P.
           OPEN INPUT NB.
           READ NB INTO M AT END DISPLAY "NO RECORD" END-READ.
           CLOSE NB.
           MOVE "-" TO S.
           MOVE "5" TO D.
           PERFORM LOOK-P.
           MOVE "+" TO S.
           MOVE "7" TO D.
           PERFORM LOOK-P.
           MOVE "-" TO S.
           MOVE "9" TO D.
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
               IF M (I:1) = D AND SEEN = "Y"
                   MOVE "Y" TO FOUND
               END-IF
           END-PERFORM.
           IF FOUND = "Y"
               DISPLAY S " IS AHEAD OF " D
           ELSE
               DISPLAY S " IS NOT AHEAD OF " D
           END-IF.
