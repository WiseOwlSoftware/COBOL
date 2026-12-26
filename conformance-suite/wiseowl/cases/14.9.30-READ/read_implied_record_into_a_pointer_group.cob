      *>--- conformance-case
      *> id: read_implied_record_into_a_pointer_group
      *> rules: [SR-14.9.30.3-2, GR-14.9.30.4-6, DOC-A.1-216]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> P has no record description entry, so a READ INTO moves its
      *> record as an alphanumeric group item (§2023:14.9.30.4 GR6)
      *> into a strongly-typed group (§2023:14.9.30.3 SR2). The
      *> characters a file holds for a pointer are the implementor's
      *> (docs/conformance, DOC-A.1-216): a token that names the same
      *> address when the run unit reads it back. So each group holds
      *> the pointer that was written, wherever its storage is: a
      *> record, an element of a table, a based item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RIRPTR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PW ASSIGN TO "RIRPTR.DAT".
           SELECT P ASSIGN TO "RIRPTR.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  PW.
       01  PWR TYPE TP.
       FD  P RECORD CONTAINS 14 CHARACTERS.
       WORKING-STORAGE SECTION.
       01  TP IS TYPEDEF STRONG.
           05 K PIC X(2).
           05 PT USAGE POINTER.
           05 N PIC 9(4).
       01  TT IS TYPEDEF STRONG.
           05 E TYPE TP OCCURS 2 TIMES.
       01  W TYPE TP.
       01  T TYPE TT.
       01  B TYPE TP BASED.
       01  D PIC X(4) VALUE "DATA".
       01  Q USAGE POINTER.
       01  I PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       P1.
           SET Q TO ADDRESS OF D.
           OPEN OUTPUT PW.
           MOVE "AB" TO K OF PWR.
           SET PT OF PWR TO Q.
           MOVE 17 TO N OF PWR.
           WRITE PWR.
           WRITE PWR.
           WRITE PWR.
           CLOSE PW.
           ALLOCATE B.
           OPEN INPUT P.
           READ P INTO W AT END DISPLAY "NONE" END-READ.
           READ P INTO E OF T (I) AT END DISPLAY "NONE" END-READ.
           READ P INTO B AT END DISPLAY "NONE" END-READ.
           CLOSE P.
           DISPLAY "RECORD " K OF W " " N OF W.
           IF PT OF W = Q DISPLAY "SAME" END-IF.
           DISPLAY "ELEMENT " K OF T (2) " " N OF T (2).
           IF PT OF T (2) = Q DISPLAY "SAME" END-IF.
           DISPLAY "BASED " K OF B " " N OF B.
           IF PT OF B = Q DISPLAY "SAME" END-IF.
           STOP RUN.
