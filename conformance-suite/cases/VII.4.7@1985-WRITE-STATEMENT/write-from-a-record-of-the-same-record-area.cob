      *>--- conformance-case
      *> id: write-from-a-record-of-the-same-record-area
      *> rules: [2002-SR-14.8.47.2-4, 1985-SR-VII.4.7.3-1]
      *> flag: {kind: syntax, at: [85, 2002]}
      *> control: write-from-a-record-of-the-same-record-area-control
      *> source-format: fixed
      *>---
      *> §1985:VII.4.7.3 SR1: "Record-name-1 and identifier-1 must not
      *> reference the same storage area." (§2002:14.8.47.2 SR4 the same
      *> with "shall".) G-REC is a record of another file, and the SAME
      *> RECORD AREA clause gives F and G one record area: "This is
      *> equivalent to an implicit redefinition of the area"
      *> (§1985:VII.2.13.4 GR2). A compiler that compares only the
      *> records of the file of record-name-1 accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M609WSA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "m609wsaf.dat".
           SELECT G ASSIGN TO "m609wsag.dat".
       I-O-CONTROL.
           SAME RECORD AREA FOR F G.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC PIC X(4).
       FD  G.
       01  G-REC PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F G.
           MOVE "GREC" TO G-REC.
<<         WRITE F-REC FROM G-REC.
           CLOSE F G.
           OPEN INPUT F.
           READ F AT END DISPLAY "NO RECORD".
           DISPLAY F-REC.
           CLOSE F.
           STOP RUN.
