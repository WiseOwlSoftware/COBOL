      *>--- conformance-case
      *> id: global_file_in_a_same_area_clause
      *> rules: [SR-13.18.27.3-2, 2014-SR-13.18.27.2-2,
      *>    2002-SR-13.16.25.2-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.27.3 SR2 (§2014:13.18.27.2 SR2, §2002:13.16.25.2
      *> SR2): "If the SAME RECORD AREA clause is specified for several
      *> files, the record description entries or the file description
      *> entries for these files shall not include the GLOBAL clause."
      *> G is global, and a SAME AREA clause without the word RECORD
      *> names it, so the rule does not touch it. Another clause of the
      *> program is a SAME RECORD AREA clause, for two other files. The
      *> contained program writes a record to G by its global name, and
      *> this program reads it back. Fails if any SAME clause excludes
      *> GLOBAL, or if a program with a SAME RECORD AREA clause may
      *> have no global file.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GLSAMA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "glsama1.dat".
           SELECT F2 ASSIGN TO "glsama2.dat".
           SELECT G ASSIGN TO "glsama3.dat".
           SELECT H ASSIGN TO "glsama4.dat".
       I-O-CONTROL.
           SAME RECORD AREA FOR F1 F2
           SAME AREA FOR G H.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(6).
       FD  F2.
       01  F2-REC PIC X(6).
       FD  G IS GLOBAL.
       01  G-REC PIC X(6).
       FD  H.
       01  H-REC PIC X(6).
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "GLSAMB"
           OPEN INPUT G
           READ G
               AT END DISPLAY "G IS EMPTY"
               NOT AT END DISPLAY "G " G-REC
           END-READ
           CLOSE G
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GLSAMB.
       PROCEDURE DIVISION.
       SUB-P.
           OPEN OUTPUT G
           MOVE "GLOBAL" TO G-REC
           WRITE G-REC
           CLOSE G
           EXIT PROGRAM.
       END PROGRAM GLSAMB.
       END PROGRAM GLSAMA.
