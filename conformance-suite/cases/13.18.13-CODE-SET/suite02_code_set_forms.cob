      *>--- conformance-case
      *> id: suite02_code_set_forms
      *> rules: [FMT-13.18.13.2, 2014-FMT-13.18.13.1,
      *>    2002-FMT-13.16.13.1, GR-13.18.13.4-3, 2014-GR-13.18.13.3-3,
      *>    2002-GR-13.16.13.3-3, 2002-FMT-13.3.4.1, 2014-FMT-13.4.4.1,
      *>    FMT-13.4.5.2, 2002-FMT-12.2.6.1, 2002-GR-13.16.13.3-2,
      *>    2014-GR-13.18.13.3-2, GR-13.18.13.4-2, 2002-SR-13.16.13.2-3, 2014-SR-13.18.13.2-3, SR-13.18.13.3-3]
      *> accept: {from: 2002}
      *> requires: [A.1-129, A.3-27, A.3-32, A.3-35, A.4.8]
      *> source-format: fixed
      *>---
      *> §2023:13.18.13.2 (§2014:13.18.13.1, §2002:13.16.13.1): the
      *> CODE-SET clause names two alphabets, or one for each class
      *> after FOR ALPHANUMERIC and FOR NATIONAL in either order, or
      *> one of them.
      *> §2023:13.18.13.4 GR3: "the specified alphabet is used for
      *> code-set conversion of all data items in each record",
      *> which the third file shows. A file without the clause
      *> shows the medium: under OTHER-SET, in which no character
      *> AB has its native code, the two alphanumeric characters
      *> are not AB, and under UTF-16 the national characters AB
      *> are 0041 and 0042 in one of the two byte orders.
      *> A compiler that converts the national item with the first
      *> alphabet, or that ignores one of the phrases, prints
      *> another line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02CSF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET OTHER-SET IS SUITE-CODE-NAME
           ALPHABET NAT-SET FOR NATIONAL IS UTF-16.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "s02csf1.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT B1 ASSIGN TO "s02csf1.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT F2 ASSIGN TO "s02csf2.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT B2 ASSIGN TO "s02csf2.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT F3 ASSIGN TO "s02csf3.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT B3 ASSIGN TO "s02csf3.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT F4 ASSIGN TO "s02csf4.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT B4 ASSIGN TO "s02csf4.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT F5 ASSIGN TO "s02csf5.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT B5 ASSIGN TO "s02csf5.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT F6 ASSIGN TO "s02csf6.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT B6 ASSIGN TO "s02csf6.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F1 CODE-SET IS OTHER-SET NAT-SET.
       01  F1-REC SELECT WHEN F1-AB.
           05  F1-A PIC X(2).
               88  F1-AB VALUE "AB".
           05  F1-N PIC N(2).
       FD  F2 CODE-SET FOR ALPHANUMERIC IS OTHER-SET
           FOR NATIONAL IS NAT-SET.
       01  F2-REC SELECT WHEN F2-AB.
           05  F2-A PIC X(2).
               88  F2-AB VALUE "AB".
           05  F2-N PIC N(2).
       FD  F3 CODE-SET FOR ALPHANUMERIC IS OTHER-SET.
       01  F3-REC.
           05  F3-A PIC X(2).
           05  F3-B PIC X(4).
       FD  F4 CODE-SET FOR NATIONAL IS NAT-SET
           FOR ALPHANUMERIC IS OTHER-SET.
       01  F4-REC SELECT WHEN F4-AB.
           05  F4-A PIC X(2).
               88  F4-AB VALUE "AB".
           05  F4-N PIC N(2).
       FD  F5 CODE-SET FOR NATIONAL IS NAT-SET.
       01  F5-REC PIC N(2).
       FD  F6 CODE-SET IS OTHER-SET.
       01  F6-REC PIC X(6).
       FD  B4.
       01  B4-REC PIC X(6).
       FD  B5.
       01  B5-REC PIC X(4).
       FD  B6.
       01  B6-REC PIC X(6).
       FD  B1.
       01  B1-REC PIC X(6).
       FD  B2.
       01  B2-REC PIC X(6).
       FD  B3.
       01  B3-REC PIC X(6).
       WORKING-STORAGE SECTION.
       01  W-RAW.
           05  W-A PIC X(2).
           05  W-B PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1 F2 F3 F4 F5 F6
           MOVE "AB" TO F1-A F2-A F3-A F4-A
           MOVE N"AB" TO F1-N F2-N F4-N F5-REC
           WRITE F1-REC
           WRITE F2-REC
           MOVE "BABA" TO F3-B
           WRITE F3-REC
           WRITE F4-REC
           WRITE F5-REC
           MOVE "ABBABA" TO F6-REC
           WRITE F6-REC
           CLOSE F1 F2 F3 F4 F5 F6
           OPEN INPUT B1
           READ B1 AT END DISPLAY "NO RECORD" END-READ
           MOVE B1-REC TO W-RAW
           CLOSE B1
           PERFORM SHOW-P
           OPEN INPUT B2
           READ B2 AT END DISPLAY "NO RECORD" END-READ
           MOVE B2-REC TO W-RAW
           CLOSE B2
           PERFORM SHOW-P
           OPEN INPUT B3
           READ B3 AT END DISPLAY "NO RECORD" END-READ
           MOVE B3-REC TO W-RAW
           CLOSE B3
           PERFORM SHOW-P
           OPEN INPUT B4
           READ B4 AT END DISPLAY "NO RECORD" END-READ
           MOVE B4-REC TO W-RAW
           CLOSE B4
           PERFORM SHOW-P
           OPEN INPUT B5
           READ B5 AT END DISPLAY "NO RECORD" END-READ
           IF B5-REC = X"00410042" OR B5-REC = X"41004200"
               DISPLAY "UTF-16"
           ELSE
               DISPLAY "OTHER"
           END-IF
           CLOSE B5
           OPEN INPUT B6
           READ B6 AT END DISPLAY "NO RECORD" END-READ
           MOVE B6-REC TO W-RAW
           CLOSE B6
           PERFORM SHOW-P
           OPEN INPUT F2
           READ F2 AT END DISPLAY "NO RECORD" END-READ
           IF F2-N = N"AB"
               DISPLAY F2-A " AND NATIONAL AB"
           END-IF
           CLOSE F2
           STOP RUN.
       SHOW-P.
           IF W-A = "AB"
               DISPLAY "NOT CONVERTED" WITH NO ADVANCING
           ELSE
               DISPLAY "CONVERTED" WITH NO ADVANCING
           END-IF
           EVALUATE TRUE
               WHEN W-B = X"00410042" OR W-B = X"41004200"
                   DISPLAY " UTF-16"
               WHEN W-B = "BABA"
                   DISPLAY " NOT CONVERTED"
               WHEN W-B (1:1) = W-A (2:1) AND W-B (2:1) = W-A (1:1)
                   DISPLAY " CONVERTED"
               WHEN OTHER
                   DISPLAY " OTHER"
           END-EVALUATE.
