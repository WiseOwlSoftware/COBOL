      *>--- conformance-case
      *> id: pb7920-code-function-identifier
      *> rules: [SR-13.18.12.3-2, GR-13.18.12.4-1,
      *>    GR-13.18.12.4-3]
      *> accept: {from: 2002}
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: it reads the report file back, and the report
      *> writer logical record structure of that file is defined by
      *> the implementor.
      *> ISO §2023:13.18.12.3 SR2 (§2002:13.16.12.2 SR2) asks an
      *> alphanumeric data item of fixed length, which a
      *> function-identifier references; §2023:13.18.12.4 GR3: "If
      *> identifier-1 is specified, it is evaluated at the start of
      *> the processing for each body group". C holds "a" for the
      *> first detail and "b" for the second, so the records' first
      *> characters are "A" and "B".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7920CO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb7920co.txt".
           SELECT CHK ASSIGN TO "pb7920co.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R-B.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  C PIC X VALUE SPACE.
       01  E PIC X VALUE "N".
       REPORT SECTION.
       RD  R-B CODE IS FUNCTION UPPER-CASE(C).
       01  D TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "1".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT RPT
           INITIATE R-B
           MOVE "a" TO C
           GENERATE D
           MOVE "b" TO C
           GENERATE D
           TERMINATE R-B
           CLOSE RPT
           OPEN INPUT CHK
           PERFORM UNTIL E = "Y"
               READ CHK
                   AT END MOVE "Y" TO E
                   NOT AT END
                       IF CHK-REC IS ALPHABETIC
                          AND CHK-REC NOT = SPACE
                           DISPLAY CHK-REC
                       END-IF
               END-READ
           END-PERFORM
           CLOSE CHK
           STOP RUN.
