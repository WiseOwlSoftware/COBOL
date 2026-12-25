      *>--- conformance-case
      *> id: code-set-of-a-from-literal-and-of-a-rewrite
      *> rules: [2002-GR-13.16.13.3-4, 2014-GR-13.18.13.3-4,
      *>    GR-13.18.13.4-4]
      *> accept: {from: 2002}
      *> requires: [A.3-15, A.3-27, A.3-32, A.3-35, A.4.13]
      *> source-format: fixed
      *>---
      *> §2014:13.18.13.3 GR4 (§2002:13.16.13.3 GR4, §2023:13.18.13.4
      *> GR4): "If there are no record description entries associated
      *> with the file, the record description used for conversion is
      *> the description of the identifier or literal specified in the
      *> FROM phrase of a WRITE or REWRITE statement specifying the FILE
      *> option."
      *> N has no record description entry. Two literals are written,
      *> and a REWRITE statement replaces the first record by the group
      *> W-NEW, which has a binary item. M reads the medium without a
      *> CODE-SET clause: the characters of each record are not the ones
      *> written, so they are converted, and the binary value is, since
      *> an item of that usage is not converted (NOTE of GR4). B reads
      *> the second record through the same alphabet, and the literal
      *> comes back.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CSFRLIT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET OTHER-SET IS SUITE-CODE-NAME.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT N ASSIGN TO "csfrlit.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT M ASSIGN TO "csfrlit.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT B ASSIGN TO "csfrlit.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  N RECORD CONTAINS 6 CHARACTERS CODE-SET IS OTHER-SET.
       FD  M RECORD CONTAINS 6 CHARACTERS.
       01  M-REC.
           05  M-T PIC X(4).
           05  M-B PIC 9(4) BINARY.
       FD  B RECORD CONTAINS 6 CHARACTERS CODE-SET IS OTHER-SET.
       01  B-REC PIC X(6).
       WORKING-STORAGE SECTION.
       01  W-NEW.
           05  W-T PIC X(4) VALUE "WXYZ".
           05  W-B PIC 9(4) BINARY VALUE 4242.
       01  W-IN PIC X(6).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT N
           WRITE FILE N FROM "ABCDEF"
           WRITE FILE N FROM "GHIJKL"
           CLOSE N
           OPEN I-O N
           READ N INTO W-IN AT END DISPLAY "NO RECORD" END-READ
           DISPLAY "FIRST " W-IN
           REWRITE FILE N FROM W-NEW
           CLOSE N
           OPEN INPUT M
           READ M AT END DISPLAY "NO RECORD" END-READ
           IF M-T = "WXYZ"
               DISPLAY "REWRITE NOT CONVERTED"
           ELSE
               DISPLAY "REWRITE CONVERTED"
           END-IF
           IF M-B = 4242
               DISPLAY "BINARY VALUE KEPT"
           ELSE
               DISPLAY "BINARY VALUE CHANGED"
           END-IF
           READ M AT END DISPLAY "NO RECORD" END-READ
           IF M-T = "GHIJ"
               DISPLAY "LITERAL NOT CONVERTED"
           ELSE
               DISPLAY "LITERAL CONVERTED"
           END-IF
           CLOSE M
           OPEN INPUT B
           READ B AT END DISPLAY "NO RECORD" END-READ
           READ B AT END DISPLAY "NO RECORD" END-READ
           DISPLAY "SECOND " B-REC
           CLOSE B
           STOP RUN.
