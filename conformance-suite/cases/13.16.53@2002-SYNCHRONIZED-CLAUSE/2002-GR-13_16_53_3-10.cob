      *>--- conformance-case
      *> id: 2002-GR-13_16_53_3-10
      *> rules: [GR-13.18.55.4-2, 2002-GR-13.16.53.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.55.4 GR2 and §2002:13.16.53.3 GR1: "no other data
      *> item occupies any of the byte positions between the leftmost
      *> and rightmost natural boundaries delimiting this data item".
      *> F1-B is synchronized between two other items; each of the
      *> three keeps its value, in the record and through the file.
      *> Where the record is aligned on the medium is the implementor's
      *> (§2023:13.18.55.4 GR11) and is not shown.
      *> Fails if an item beside F1-B shares a position with it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SYNCF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "SYNCF.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC.
           05  F1-A    PIC X.
           05  F1-B    PIC S9(9) COMP SYNCHRONIZED.
           05  F1-C    PIC X(3).
       WORKING-STORAGE SECTION.
       01  W-B         PIC Z(8)9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1
           MOVE "A" TO F1-A
           MOVE 123456789 TO F1-B
           MOVE "XYZ" TO F1-C
           WRITE F1-REC
           CLOSE F1
           OPEN INPUT F1
           READ F1
               AT END DISPLAY "EOF"
           END-READ
           DISPLAY F1-A
           MOVE F1-B TO W-B
           DISPLAY W-B
           DISPLAY F1-C
           CLOSE F1
           STOP RUN.
