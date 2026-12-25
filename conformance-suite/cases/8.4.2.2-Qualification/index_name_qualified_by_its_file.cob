      *>--- conformance-case
      *> id: index_name_qualified_by_its_file
      *> rules: [2002-FMT-8.4.1.1.1, 2014-FMT-8.4.1.1.1, FMT-8.4.2.2.2,
      *>    2014-SR-8.4.1.1.2-6, SR-8.4.2.2.3-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:8.4.1.1.1, format 3: an index-name is followed by data
      *> qualifiers and a file or report qualifier, each after IN or OF;
      *> format 1 gives a data-name the same.
      *> §2014:8.4.1.1.2 SR6: "The qualification of an index-name may
      *> include the name of the table with which the index-name is
      *> associated, as well as any name by which that table can be
      *> qualified": IX IN T OF R IN F2 has the table, its record and its
      *> file, IX OF F1 the file alone, IX OF R OF F2 the record and the
      *> file. §2023:8.4.2.2.3 SR6 is the same rule.
      *> The records of F1 and F2 have the same names and each its own
      *> index. IX of F1 is 1, IX of F2 is 3, so the first element of
      *> the one table is A and the third of the other is Z. A compiler
      *> that takes no file-name for an index refuses the program, and
      *> one that has one index for the two shows another letter.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IXFILEQ.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "IXFILEQ1.DAT".
           SELECT F2 ASSIGN TO "IXFILEQ2.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R.
          05 T PIC X OCCURS 3 TIMES INDEXED BY IX.
       FD F2.
       01 R.
          05 T PIC X OCCURS 3 TIMES INDEXED BY IX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1 F2
           MOVE "ABC" TO R OF F1
           MOVE "XYZ" TO R IN F2
           SET IX OF F1 TO 1
           SET IX IN T OF R IN F2 TO 3
           DISPLAY T OF F1 (IX IN F1)
           DISPLAY T IN R OF F2 (IX OF R OF F2)
           CLOSE F1 F2
           STOP RUN.
