      *>--- conformance-case
      *> id: pb5978-file-name-as-data-cites-2002
      *> rules: [2002-FMT-12.3.4.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB5978. A refusal at 2002. §2002:8.4.1: "In order to
      *> use a resource, a statement shall contain a reference that
      *> uniquely identifies that resource." FX is a file-name, which
      *> the file control entry declares (§2002:12.3.4: "The file
      *> control entry declares the relevant physical attributes of a
      *> file"), so MOVE FX TO Y names no data item and is refused
      *> (COBOL1639). The message cites the 2002 clauses, where it
      *> cited §2023:12.4.5 and §2023:8.4.2.1 before the fix.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5978F2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FX ASSIGN TO "pb5978f2.dat".
       DATA DIVISION.
       FILE SECTION.
       FD FX.
       01 FX-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 Y PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FX TO Y
           DISPLAY "NOT REFUSED"
           STOP RUN.
