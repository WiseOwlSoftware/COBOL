      *>--- conformance-case
      *> id: write_file_from_a_national_function
      *> rules: [SR-14.9.51.3-10, 2014-SR-14.9.47.2-10,
      *>    2002-SR-14.8.47.2-10, 2014-GR-14.9.47.3-6, GR-14.9.51.4-8,
      *>    2002-GR-14.8.47.3-5]
      *> accept: {from: 2002}
      *> requires: [A.4.13]
      *> source-format: fixed
      *>---
      *> §2023:14.9.51.3 SR10 (§2014:14.9.47.2 SR10 and §2002:14.8.47.2
      *> SR10 the same): "If identifier-1 references a function and the
      *> FILE phrase is specified, identifier-1 shall reference an
      *> alphanumeric or national function."
      *> UPPER-CASE of a national argument is of the type national
      *> (§2023:15.97.1). The record is read back into a national item.
      *> Fails if the national function is refused, or the record does
      *> not hold the national characters. §2023:14.9.51.4 GR8 a: the
      *> implicit record is one "having the same class, category, usage,
      *> and length as the returned value of the intrinsic function".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WFNATF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "wfnatf.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R-N PIC N(4).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       01  W-N PIC N(4) VALUE N"efgh".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
           WRITE FILE F FROM FUNCTION UPPER-CASE (W-N)
           DISPLAY "N " FS
           CLOSE F
           OPEN INPUT F
           READ F AT END DISPLAY "END" END-READ
           IF R-N = N"EFGH" DISPLAY "NATIONAL"
               ELSE DISPLAY "OTHER" END-IF
           CLOSE F
           STOP RUN.
