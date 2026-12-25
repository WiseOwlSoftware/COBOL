      *>--- conformance-case
      *> id: pb7031_same_clause_forms_85
      *> rules: [1985-SR-VII.2.10.3-1, 1985-SR-VII.2.13.3-1,
      *>     1985-SR-VII.2.13.3-2, 1985-SR-VII.2.3.3-2,
      *>    2014-GR-12.4.6.3-2, 1985-GR-VII.2.13.4-2,
      *>    1985-SR-VII.2.13.3-3]
      *> accept: [85, 2002, 2014]
      *> source-format: fixed
      *>---
      *> §1985:VII.2.13.3 SR1, SR2 and §1985:VII.2.10.3 SR1 (THE SAME
      *> CLAUSE, THE I-O-CONTROL PARAGRAPH). SR1: both file-names of a
      *> SAME clause are named in the FILE-CONTROL paragraph of the
      *> same program; SR2: neither names an external file connector
      *> (no EXTERNAL clause is written). §1985:VII.2.10.3 SR1: "The
      *> order of appearance of the clauses is immaterial", so the
      *> I-O-CONTROL paragraph lists the SAME AREA clause before the
      *> SAME RECORD AREA clause, and the SAME RECORD AREA clause
      *> carries the sharing the program reads back.
      *> The SAME RECORD AREA clause (GR2 of §1985:VII.2.13.4) makes the
      *> record areas of FA and FB one area, "records are aligned on
      *> the leftmost character position": SHARED moved to FA-REC
      *> (6 characters) is SHAR in FB-REC (4 characters). The SAME AREA
      *> clause shares the files FC and FG; GR1 forbids having both
      *> open at once, so they are opened one after the other: FC then
      *> FG. §1985:VII.2.3.3 SR2: each file-name is in one SELECT
      *> clause and has a file description entry of the same program.
      *> Expected: the records read back.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7031E.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FA ASSIGN TO "pb7031ea.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT FB ASSIGN TO "pb7031eb.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT FC ASSIGN TO "pb7031ec.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT FG ASSIGN TO "pb7031ed.dat"
               ORGANIZATION IS SEQUENTIAL.
       I-O-CONTROL.
           SAME AREA FOR FC FG
           SAME RECORD AREA FOR FA FB.
       DATA DIVISION.
       FILE SECTION.
       FD  FA.
       01  FA-REC PIC X(6).
       FD  FB.
       01  FB-REC PIC X(4).
       FD  FC.
       01  FC-REC PIC X(3).
       FD  FG.
       01  FG-REC PIC X(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT FA FB.
           MOVE "SHARED" TO FA-REC.
           DISPLAY "FB AREA " FB-REC.
           WRITE FA-REC.
           CLOSE FA FB.
           OPEN OUTPUT FC.
           MOVE "CCC" TO FC-REC.
           WRITE FC-REC.
           CLOSE FC.
           OPEN OUTPUT FG.
           MOVE "DDD" TO FG-REC.
           WRITE FG-REC.
           CLOSE FG.
           OPEN INPUT FC.
           READ FC AT END DISPLAY "FC EMPTY".
           DISPLAY "FC " FC-REC.
           CLOSE FC.
           OPEN INPUT FG.
           READ FG AT END DISPLAY "FG EMPTY".
           DISPLAY "FG " FG-REC.
           CLOSE FG.
           STOP RUN.
