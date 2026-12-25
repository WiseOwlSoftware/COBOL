      *>--- conformance-case
      *> id: suite02_index_argument_by_content
      *> rules: [2002-SR-14.7.1.2.2-L2.2, 2014-SR-14.8.1.2.2-L2.2,
      *>    2002-GR-14.1.3-9, 2014-GR-14.2.3-9]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:14.7.1.2.2 rule 2 b), §2014:14.8.1.2.2 rule 2 b):
      *> for a formal parameter that is an index data item the
      *> conformance rules are those of a SET statement, so an
      *> index data item is a valid argument, and the program that
      *> is called gets its value: the third element. The control
      *> of 2002-SR-14_7_1_2_2-L2_2-2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02IXP IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L-IX USAGE INDEX.
       PROCEDURE DIVISION USING L-IX.
       END PROGRAM S02IXP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02IXM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM S02IXP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N USAGE INDEX.
       01  T VALUE "ABCDE".
           05  E PIC X OCCURS 5 INDEXED BY X.
       PROCEDURE DIVISION.
       MAIN-P.
           SET X TO 3
           SET N TO X
           CALL S02IXP USING BY CONTENT N
           STOP RUN.
       END PROGRAM S02IXM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02IXP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T VALUE "PQRST".
           05  E PIC X OCCURS 5 INDEXED BY X.
       LINKAGE SECTION.
       01  L-IX USAGE INDEX.
       PROCEDURE DIVISION USING L-IX.
       MAIN-P.
           SET X TO L-IX
           DISPLAY E (X)
           EXIT PROGRAM.
       END PROGRAM S02IXP.
