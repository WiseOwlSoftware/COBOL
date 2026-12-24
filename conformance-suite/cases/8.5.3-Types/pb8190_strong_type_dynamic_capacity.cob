      *>--- conformance-case
      *> id: pb8190_strong_type_dynamic_capacity
      *> rules: [GR-8.5.3.1-p6, 2014-GR-8.5.3-p6]
      *> accept: {from: 2014}
      *> requires: [A.4.4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8190. Two REC-T with a dynamic-capacity table of one
      *> element, at one place: the elements correspond, and the FROM
      *> and TO phrases are not among what 2014 8.5.3 (2023 8.5.3.1)
      *> compares. A TO value "may be exceeded with a nonfatal
      *> exception" (2014 8.5.1.6.3, 2023 8.5.1.9.1), so it bounds no
      *> item. The called program sees the caller's two occurrences and
      *> adds one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8190K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC-T IS TYPEDEF STRONG.
           05  G OCCURS DYNAMIC CAPACITY IN CAP FROM 2 TO 5.
               10  F PIC X(2).
       01  R TYPE REC-T.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "AB" TO F OF R (1).
           MOVE "CD" TO F OF R (2).
           CALL "PB8190L" AS NESTED USING R.
           DISPLAY "2 " F OF R (1) F OF R (2) F OF R (3).
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8190L.
       DATA DIVISION.
       LINKAGE SECTION.
       01  REC-T IS TYPEDEF STRONG.
           05  G OCCURS DYNAMIC FROM 0 TO 9.
               10  F PIC X(2).
       01  P TYPE REC-T.
       PROCEDURE DIVISION USING P.
       SUB-PARA.
           DISPLAY "1 " F OF P (1) F OF P (2).
           MOVE "EF" TO F OF P (3).
           GOBACK.
       END PROGRAM PB8190L.
       END PROGRAM PB8190K.
