      *>--- conformance-case
      *> id: format_moves_a_trailing_sign_ahead
      *> rules: [GR-13.18.24.4-8, 2014-GR-13.18.24.3-8,
      *>    2002-GR-13.16.22.3-8]
      *> accept: {from: 2002}
      *> requires: [A.1-84, A.3-23, A.4.8]
      *> source-format: fixed
      *>---
      *> §2023:13.18.24.4 GR8 (§2014:13.18.24.3 GR8, §2002:13.16.22.3
      *> GR8): each selected item is formatted for output, and "Signs
      *> are presented as SIGN IS LEADING SEPARATE". F-N has a sign of
      *> its own that is TRAILING SEPARATE, behind the digits. The file
      *> is read again with no FORMAT clause, and the sign stands
      *> before the digit other than 0 in each record. Neither the
      *> number of digits nor a decimal point matters.
      *> Fails if an item with a separate sign is written as it is:
      *> its sign comes after the digit.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FMTTRSEP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "fmttrsep.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT B ASSIGN TO "fmttrsep.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F RECORD IS VARYING IN SIZE FROM 1 TO 80 CHARACTERS
           FORMAT CHARACTER DATA.
       01  F-REC.
           05  F-N PIC S9(3) SIGN IS TRAILING SEPARATE CHARACTER.
       FD  B RECORD IS VARYING IN SIZE FROM 1 TO 80 CHARACTERS.
       01  B-REC PIC X(80).
       WORKING-STORAGE SECTION.
       01  M     PIC X(80).
       01  S     PIC X.
       01  D     PIC X.
       01  I     PIC 99.
       01  FOUND PIC X.
       01  SEEN  PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F.
           MOVE -1 TO F-N.
           WRITE F-REC.
           MOVE 2 TO F-N.
           WRITE F-REC.
           CLOSE F.
           OPEN INPUT B.
           READ B INTO M AT END DISPLAY "NO RECORD" END-READ.
           MOVE "-" TO S.
           MOVE "1" TO D.
           PERFORM LOOK-P.
           READ B INTO M AT END DISPLAY "NO RECORD" END-READ.
           MOVE "+" TO S.
           MOVE "2" TO D.
           PERFORM LOOK-P.
           CLOSE B.
           STOP RUN.
       LOOK-P.
           MOVE "N" TO SEEN FOUND.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 79
               IF M (I:1) = S
                   MOVE "Y" TO SEEN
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
