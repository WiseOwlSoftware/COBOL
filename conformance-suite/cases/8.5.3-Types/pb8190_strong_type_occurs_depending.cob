      *>--- conformance-case
      *> id: pb8190_strong_type_occurs_depending
      *> rules: [GR-8.5.3.1-p6, 2002-GR-8.5.3-p6, 2014-GR-8.5.3-p6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8190. An occurs-depending table has the items of its
      *> maximum number of occurrences: "This does not imply that the
      *> length of the subject of the entry is variable, but that the
      *> number of occurrences is variable" (2002 13.16.36.3 GR7, 2014
      *> 13.18.38.3 GR7, 2023 13.18.38.4 GR7), and "for an argument or
      *> formal parameter that is described as an occurs-depending group
      *> item passed by reference, the maximum length is used" (2002
      *> 14.7.1.1, 2014 14.8.1.1, 2023 14.8.2.2). So REC-T with OCCURS 1
      *> TO 3 is equivalent to REC-T with OCCURS 3, the minimum and
      *> data-name-1 being no part of what 8.5.3 compares. All three
      *> items are filled while the table has three occurrences.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8190E.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  DN PIC 9 VALUE 3.
       01  REC-T IS TYPEDEF STRONG.
           05  G OCCURS 1 TO 3 DEPENDING ON DN.
               10  F PIC X(2).
       01  R TYPE REC-T.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "AB" TO F OF R (1).
           MOVE "CD" TO F OF R (2).
           MOVE "EF" TO F OF R (3).
           CALL "PB8190F" AS NESTED USING R.
           DISPLAY "2 " F OF R (1) F OF R (2) F OF R (3).
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8190F.
       DATA DIVISION.
       LINKAGE SECTION.
       01  REC-T IS TYPEDEF STRONG.
           05  G OCCURS 3.
               10  F PIC X(2).
       01  P TYPE REC-T.
       PROCEDURE DIVISION USING P.
       SUB-PARA.
           DISPLAY "1 " F OF P (1) F OF P (2) F OF P (3).
           MOVE "ZZ" TO F OF P (3).
           GOBACK.
       END PROGRAM PB8190F.
       END PROGRAM PB8190E.
