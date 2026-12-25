      *>--- conformance-case
      *> id: suite02_unlisted_characters_in_native_order
      *> rules: [2002-GR-12.2.6.3-7, 2014-GR-12.3.6.3-7, GR-12.3.7.4-7]
      *> accept: {from: 2002}
      *> requires: [A.3-41]
      *> source-format: fixed
      *>---
      *> §2023:12.3.7.4 GR7 k) 3 (§2014:12.3.6.3 GR7 and §2002:12.2.6.3
      *> GR7 the same): the characters that the literal phrase does not
      *> specify are above every specified one, and "The relative order
      *> within the set of these unspecified characters is unchanged
      *> from the native collating sequence."
      *> What the native order is, the implementor says; but it is the
      *> order of the keys of a file without a COLLATING SEQUENCE
      *> clause (§2023:12.4.5.7.4 GR4). The files F and G hold the same
      *> five keys and only F has the clause, with an alphabet that
      *> lists Z alone. Read in ascending order, F gives Z and then the
      *> other four in the order of G. Fails if Z is not first or two
      *> of the others are exchanged.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7AUNL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET Z-LOW IS "Z".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "R7AUNLF.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS FK
               COLLATING SEQUENCE IS Z-LOW.
           SELECT G ASSIGN TO "R7AUNLG.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS GK.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  FR.
           05  FK PIC X.
       FD  G.
       01  GR.
           05  GK PIC X.
       WORKING-STORAGE SECTION.
       01  T-ALL VALUE "MbZA1".
           05  T PIC X OCCURS 5.
       01  I PIC 9.
       01  I-X PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F G
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 5
               MOVE T (I) TO FK GK
               WRITE FR INVALID KEY DISPLAY "F INVALID KEY"
               END-WRITE
               WRITE GR INVALID KEY DISPLAY "G INVALID KEY"
               END-WRITE
           END-PERFORM
           CLOSE F G
           OPEN INPUT F G
           READ F NEXT RECORD AT END DISPLAY "F AT END" END-READ
           IF FK = "Z" DISPLAY "Z FIRST"
           ELSE DISPLAY "Z NOT FIRST" END-IF
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 4
               READ F NEXT RECORD AT END DISPLAY "F AT END"
               END-READ
               READ G NEXT RECORD AT END DISPLAY "G AT END"
               END-READ
               IF GK = "Z"
                   READ G NEXT RECORD AT END DISPLAY "G AT END"
                   END-READ
               END-IF
               MOVE I TO I-X
               IF FK = GK DISPLAY "KEY " I-X " AS IN NATIVE ORDER"
               ELSE DISPLAY "KEY " I-X " IN ANOTHER ORDER" END-IF
           END-PERFORM
           CLOSE F G
           STOP RUN.
