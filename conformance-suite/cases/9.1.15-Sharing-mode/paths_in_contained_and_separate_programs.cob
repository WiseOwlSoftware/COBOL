      *>--- conformance-case
      *> id: paths_in_contained_and_separate_programs
      *> rules: [GR-9.1.15-p7, 2014-GR-9.1.14-p7, 2002-GR-9.1.14-p7]
      *> accept: {from: 2002}
      *> requires: [A.4.7]
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 §2023:9.1.15 p7 (GR-9.1.15-p7): "Multiple
      *> paths of access may exist in the same runtime element,
      *> contained elements, separate runtime elements within the same
      *> run unit, or runtime elements in different run units."
      *> The outer program holds the file open while a contained program
      *> and a separately compiled one each open it again. Each reads
      *> AAAAA through its own path, and the outer READ then gets BBBBB:
      *> a shared position or a refused OPEN changes a line.
      *> §2014:9.1.14 p7 and §2002:9.1.14 p7 are the same rule.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PATHS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "paths.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01 ST PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F
           MOVE "AAAAA" TO F-REC
           WRITE F-REC
           MOVE "BBBBB" TO F-REC
           WRITE F-REC
           CLOSE F
           OPEN INPUT F
           READ F AT END CONTINUE END-READ
           DISPLAY "OUTER1=" ST " " F-REC
           CALL "INNER"
           CALL "PATHS2"
           READ F AT END CONTINUE END-READ
           DISPLAY "OUTER2=" ST " " F-REC
           CLOSE F
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT G ASSIGN TO "paths.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS G-ST
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL.
       DATA DIVISION.
       FILE SECTION.
       FD G.
       01 G-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01 G-ST PIC XX.
       PROCEDURE DIVISION.
       P.
           OPEN INPUT G
           READ G AT END CONTINUE END-READ
           DISPLAY "CONTAINED=" G-ST " " G-REC
           CLOSE G
           GOBACK.
       END PROGRAM INNER.
       END PROGRAM PATHS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PATHS2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT H ASSIGN TO "paths.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS H-ST
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL.
       DATA DIVISION.
       FILE SECTION.
       FD H.
       01 H-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01 H-ST PIC XX.
       PROCEDURE DIVISION.
       P.
           OPEN INPUT H
           READ H AT END CONTINUE END-READ
           DISPLAY "SEPARATE=" H-ST " " H-REC
           CLOSE H
           GOBACK.
       END PROGRAM PATHS2.
