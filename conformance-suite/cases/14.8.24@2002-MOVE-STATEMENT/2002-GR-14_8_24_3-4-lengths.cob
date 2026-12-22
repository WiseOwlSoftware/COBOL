      *>--- conformance-case
      *> id: 2002-GR-14_8_24_3-4-lengths
      *> rules: [2002-GR-14.8.24.3-4]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:14.8.24.3 GR4 b 3 a and c: a sender of 35 characters is
      *> its rightmost 31, for a data item and for a literal; the
      *> first four digits, 1111, are not of them.
      *> GR4 a: alphanumeric to national is left-justified and
      *> space-filled. GR4 d: the alphanumeric "101" to a PIC 1(4)
      *> item is 1010, aligned left with zero fill.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MOVELEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 L35  PIC X(35)
               VALUE "11112222233333444445555566666777778".
       01 N31  PIC 9(31).
       01 X31  PIC X(31).
       01 NT   PIC N(4).
       01 XB   PIC X(3) VALUE "101".
       01 BR   PIC 1(4).
       01 X4   PIC X(4).
       PROCEDURE DIVISION.
           MOVE L35 TO N31
           MOVE N31 TO X31
           DISPLAY X31
           MOVE ZERO TO N31
           MOVE "11112222233333444445555566666777778" TO N31
           MOVE N31 TO X31
           DISPLAY X31
           MOVE "AB" TO NT
           IF NT = N"AB  "
               DISPLAY "NATIONAL OK"
           ELSE
               DISPLAY "NATIONAL WRONG"
           END-IF
           MOVE XB TO BR
           MOVE BR TO X4
           DISPLAY X4
           STOP RUN.
