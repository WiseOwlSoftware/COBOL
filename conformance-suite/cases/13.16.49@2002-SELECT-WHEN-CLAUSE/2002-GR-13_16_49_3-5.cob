      *>--- conformance-case
      *> id: 2002-GR-13_16_49_3-5
      *> rules: [FMT-13.18.51.2, 2002-FMT-13.16.49.1]
      *> accept: {from: 2002}
      *> requires: [A.4.8]
      *> source-format: fixed
      *>---
      *> §2023:13.18.51.2 and §2002:13.16.49.1, the two forms of the
      *> clause: a condition-name, and OTHER. The file has neither a
      *> CODE-SET nor a FORMAT clause. Whether the clause takes effect
      *> then is the implementor's (§2023:13.18.51.4 GR5,
      *> §2002:13.16.49.3 GR5) and is not shown: IS-A selects REC-A for
      *> the first record and OTHER selects REC-B for the second, and
      *> there is nothing to convert, so the two records come back
      *> either way.
      *> Fails if a form is refused, or if a record written under it is
      *> not read back.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SELWHEN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT TFILE ASSIGN TO "SELWHEN.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  TFILE.
       01  REC-A SELECT WHEN IS-A.
           05  A-TYPE        PIC X.
               88  IS-A      VALUE "A".
           05  A-DATA        PIC X(5).
       01  REC-B SELECT WHEN OTHER.
           05  B-TYPE        PIC X.
           05  B-DATA        PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT TFILE
           MOVE "A" TO A-TYPE
           MOVE "HELLO" TO A-DATA
           WRITE REC-A
           MOVE "B" TO B-TYPE
           MOVE "WORLD" TO B-DATA
           WRITE REC-B
           CLOSE TFILE
           OPEN INPUT TFILE
           READ TFILE
               AT END DISPLAY "EOF1"
           END-READ
           IF IS-A
               DISPLAY "A " A-DATA
           ELSE
               DISPLAY "NOT A"
           END-IF
           READ TFILE
               AT END DISPLAY "EOF2"
           END-READ
           DISPLAY B-TYPE " " B-DATA
           READ TFILE
               AT END DISPLAY "EOF"
           END-READ
           CLOSE TFILE
           STOP RUN.
