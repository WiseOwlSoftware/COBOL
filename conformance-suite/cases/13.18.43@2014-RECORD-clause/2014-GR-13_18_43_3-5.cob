      *>--- conformance-case
      *> id: 2014-GR-13_18_43_3-5
      *> rules: [2014-GR-13.18.43.3-5]
      *> accept: [2014]
      *> source-format: fixed
      *>---
      *> §2014:13.18.43.3 GR5: with no RECORD clause an implicit format
      *> 1 or format 2 clause "is defined by the implementor with the
      *> following characteristics": under format 1 "integer-1 shall
      *> be the record size of the largest record description entry",
      *> under format 2 integer-3 is that of the largest too. The
      *> smallest one counts only under format 2, which is the
      *> implementor's choice, so no record shorter than the largest
      *> is read here.
      *> F has descriptions of 4, 9 and 6 characters. A record of 9 is
      *> written and read back, by READ and by READ INTO, with 00 and
      *> all 9 characters under either format.
      *> Fails if the size is that of the first or the last record
      *> description, or of the smallest.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RMIN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "rmin.dat" ORGANIZATION SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  FA PIC X(4).
       01  FB PIC X(9).
       01  FC PIC X(6).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       01  W PIC X(12).
       PROCEDURE DIVISION.
       P0.
           OPEN OUTPUT F.
           MOVE "ABCDEFGHI" TO FB.
           WRITE FB.
           DISPLAY "WRITE " FS.
           MOVE "JKLMNOPQR" TO FB.
           WRITE FB.
           DISPLAY "WRITE " FS.
           CLOSE F.
           OPEN INPUT F.
           READ F AT END DISPLAY "END" END-READ.
           DISPLAY "READ " FS " " FB.
           READ F INTO W AT END DISPLAY "END" END-READ.
           DISPLAY "READ " FS " " W "|".
           READ F AT END DISPLAY "END " FS END-READ.
           CLOSE F.
           STOP RUN.
