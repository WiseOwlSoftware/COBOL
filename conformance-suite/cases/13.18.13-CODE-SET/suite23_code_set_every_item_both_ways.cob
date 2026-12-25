      *>--- conformance-case
      *> id: suite23_code_set_every_item_both_ways
      *> rules: [GR-13.18.13.4-3, GR-13.18.13.4-6,
      *>    2002-GR-13.16.13.3-3, 2002-GR-13.16.13.3-6,
      *>    2014-GR-13.18.13.3-3, 2014-GR-13.18.13.3-6,
      *>    2002-GR-9.1.1-p6, 2014-GR-9.1.1-p6, GR-13.18.13.4-1,
      *>    2014-GR-13.18.13.3-1, 2002-GR-13.16.13.3-1,
      *>    GR-13.18.13.4-2, 2014-GR-13.18.13.3-2,
      *>    2002-GR-13.16.13.3-2, 2014-FMT-13.4.4.1, GR-13.18.13.4-7,
      *>    2014-GR-13.18.13.3-7, 2002-GR-13.16.13.3-7]
      *> accept: {from: 2002}
      *> requires: [A.1-129, A.3-27, A.3-32, A.3-35]
      *> source-format: fixed
      *>---
      *> §2023:13.18.13.4 GR3: with no SELECT WHEN clause "the specified
      *> alphabet is used for code-set conversion of all data items in
      *> each record". GR6: on output each native character is replaced
      *> by its associated coded character, on input each coded
      *> character by its native one. (§2014:13.18.13.3 and
      *> §2002:13.16.13.3 GR3 and GR6 are the same rules.)
      *> §2014:9.1.1 and §2002:9.1.1: "any translation required by the
      *> presence of a CODE-SET or FORMAT clause is accomplished".
      *> The names of code sets are the implementor's (§2023:12.3.7.3
      *> SR15): SUITE-CODE-NAME is one whose codes for the characters
      *> used here are not the native ones. The codes are not shown.
      *> F has two record descriptions: a text item and a number with a
      *> separate sign, and one elementary item. B reads the same file
      *> with no CODE-SET clause, so it gives what is on the medium: no
      *> character of either record has its native code, and A, B, 1 and
      *> 2 have the same code in both records. F reads its own records
      *> back. Then a REWRITE replaces -12 by +34, and the medium is
      *> read once more: again no character has its native code, and
      *> the + is that of the second record.
      *> B opens a file made with another code set, a fixed file
      *> attribute (§2023:9.1.6). "The implementor defines which of the
      *> fixed-file attributes are validated during the execution of
      *> the OPEN statement" (§2023:14.9.27.4 GR10, Annex A.1 item
      *> 129), and the program assumes that the code set is not one of
      *> them. A compiler that validates it gives I-O status 39 here
      *> and conforms.
      *> Fails if the clause is ignored, if one direction is not
      *> converted, or if an item after the first of a record, or the
      *> second record description, is left out.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23CSEV.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET OTHER-SET IS SUITE-CODE-NAME.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "s23csev.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT B ASSIGN TO "s23csev.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F CODE-SET IS OTHER-SET.
       01  F-ONE.
           05  F-A PIC X(2).
           05  F-N PIC S99 SIGN IS LEADING SEPARATE CHARACTER.
       01  F-TWO PIC X(5).
       FD  B.
       01  B-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  T-NATIVE.
           05  N-1 PIC X(5) VALUE "AB-12".
           05  N-2 PIC X(5) VALUE "BA21+".
       01  T-MEDIUM.
           05  M-1 PIC X(5).
           05  M-2 PIC X(5).
       01  I PIC 99.
       01  SAME-CODES PIC 99.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F.
           MOVE "AB" TO F-A.
           MOVE -12 TO F-N.
           WRITE F-ONE.
           MOVE "BA21+" TO F-TWO.
           WRITE F-TWO.
           CLOSE F.
           PERFORM MEDIUM-P.
           IF M-1 (1:1) = M-2 (2:1) AND M-1 (2:1) = M-2 (1:1)
                   AND M-1 (4:1) = M-2 (4:1)
                   AND M-1 (5:1) = M-2 (3:1)
                   AND M-1 (3:1) NOT = M-2 (5:1)
               DISPLAY "ONE CODE FOR ONE CHARACTER"
           ELSE
               DISPLAY "CODES MIXED"
           END-IF.
           OPEN INPUT F.
           READ F AT END DISPLAY "NO RECORD" END-READ.
           DISPLAY "READ BACK " F-ONE.
           READ F AT END DISPLAY "NO RECORD" END-READ.
           DISPLAY "READ BACK " F-TWO.
           CLOSE F.
           OPEN I-O F.
           READ F AT END DISPLAY "NO RECORD" END-READ.
           MOVE +34 TO F-N.
           REWRITE F-ONE.
           CLOSE F.
           MOVE "AB+34" TO N-1.
           PERFORM MEDIUM-P.
           IF M-1 (3:1) = M-2 (5:1)
               DISPLAY "THE SIGN IS REWRITTEN"
           ELSE
               DISPLAY "THE SIGN IS NOT REWRITTEN"
           END-IF.
           OPEN INPUT F.
           READ F AT END DISPLAY "NO RECORD" END-READ.
           DISPLAY "READ BACK " F-ONE.
           CLOSE F.
           STOP RUN.
       MEDIUM-P.
           OPEN INPUT B.
           READ B AT END DISPLAY "NO RECORD" END-READ.
           MOVE B-REC TO M-1.
           READ B AT END DISPLAY "NO RECORD" END-READ.
           MOVE B-REC TO M-2.
           CLOSE B.
           MOVE 0 TO SAME-CODES.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 10
               IF T-MEDIUM (I:1) = T-NATIVE (I:1)
                   ADD 1 TO SAME-CODES
               END-IF
           END-PERFORM.
           IF SAME-CODES = 0
               DISPLAY "EVERY CHARACTER CONVERTED"
           ELSE
               DISPLAY "CHARACTERS NOT CONVERTED"
           END-IF.
