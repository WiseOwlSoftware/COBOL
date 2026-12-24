      *>--- conformance-case
      *> id: files_sharing_not_fixed_attribute
      *> rules: [GR-9.1.6-p1]
      *> accept: {from: 2023}
      *> requires: [A.4.7]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:9.1.6: the sharing mode is not a fixed file attribute,
      *> so a file created under one may be opened under another.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C11MX3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F-NO ASSIGN TO "L1C11MX3.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS NO-ST
               SHARING WITH NO OTHER.
           SELECT F-A1 ASSIGN TO "L1C11MX3.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS A1-ST
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL.
           SELECT F-A2 ASSIGN TO "L1C11MX3.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS A2-ST
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL.
       DATA DIVISION.
       FILE SECTION.
       FD F-NO.
       01 NO-REC PIC X(5).
       FD F-A1.
       01 A1-REC PIC X(5).
       FD F-A2.
       01 A2-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01 NO-ST PIC XX.
       01 A1-ST PIC XX.
       01 A2-ST PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F-NO.
           MOVE "NO001" TO NO-REC.
           WRITE NO-REC.
           CLOSE F-NO.
           DISPLAY "NO-CREATE=" NO-ST.
           OPEN INPUT F-A1.
           OPEN INPUT F-A2.
           DISPLAY "A1=" A1-ST " A2=" A2-ST.
           OPEN INPUT F-NO.
           DISPLAY "NO-WHILE=" NO-ST.
           CLOSE F-A1 F-A2.
           OPEN INPUT F-NO.
           DISPLAY "NO-ALONE=" NO-ST.
           OPEN INPUT F-A1.
           DISPLAY "A1-WHILE=" A1-ST.
           CLOSE F-NO.
           OPEN OUTPUT F-A1.
           MOVE "AL001" TO A1-REC.
           WRITE A1-REC.
           CLOSE F-A1.
           DISPLAY "A1-CREATE=" A1-ST.
           OPEN INPUT F-NO.
           DISPLAY "NO-AFTER=" NO-ST.
           CLOSE F-NO.
           STOP RUN.
