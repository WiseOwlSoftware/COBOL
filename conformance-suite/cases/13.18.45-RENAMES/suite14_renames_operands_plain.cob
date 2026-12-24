      *>--- conformance-case
      *> id: suite14_renames_operands_plain
      *> rules: [SR-13.18.45.3-6, 2014-SR-13.18.45.2-6, SR-13.18.45.3-7,
      *>    2014-SR-13.18.45.2-7, SR-13.18.45.3-10,
      *>    2014-SR-13.18.45.2-10]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2014:13.18.45.2 SR6: "Neither data-name-2 nor data-name-3
      *> shall refer to an entry within a record whose data description
      *> entry includes the CONSTANT RECORD clause." K is such a
      *> record; the entries renamed are those of R and of S, which are
      *> not.
      *> SR7: "Data-name-2 and data-name-3 shall not be subscripted."
      *> Each is written as a bare data-name.
      *> SR10: "The area described by data-name-2 THROUGH data-name-3
      *> shall define an integral number of bytes." R1, R2 and R3 cover
      *> alphanumeric character positions only. S1 begins and ends with
      *> an alphanumeric item and holds four bits between them, so its
      *> area is a whole number of bytes whatever the size of a byte.
      *> R1 is all of R after its first item, R2 a group alone, R3 an
      *> item through the first item of the group. S1 is the same
      *> storage as S, so the two are equal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14RENPL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  K CONSTANT RECORD.
           05  K1 PIC X(2) VALUE "K1".
           05  K2 PIC X(2) VALUE "K2".
       01  R.
           05  Z PIC X VALUE "<".
           05  A PIC X(2) VALUE "AA".
           05  B.
               10  B1 PIC X VALUE "B".
               10  B2 PIC 9(2) VALUE 12.
           05  C PIC X(3) VALUE "CCC".
       66  R1 RENAMES A THRU C.
       66  R2 RENAMES B.
       66  R3 RENAMES A THROUGH B1.
       01  S.
           05  P PIC X VALUE "P".
           05  Q PIC 1(4) USAGE BIT VALUE B"1010".
           05  T PIC X VALUE "T".
       66  S1 RENAMES P THRU T.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "K " K1 K2
           DISPLAY "R1 " R1
           DISPLAY "R2 " R2
           DISPLAY "R3 " R3
           IF S1 = S
               DISPLAY "S1 = S"
           ELSE
               DISPLAY "S1 ?"
           END-IF
           STOP RUN.
