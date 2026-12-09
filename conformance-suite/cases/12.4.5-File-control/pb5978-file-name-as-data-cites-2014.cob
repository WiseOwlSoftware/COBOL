*>--- conformance-case
*> id: pb5978-file-name-as-data-cites-2014
*> rules: [FMT-12.4.5.1]
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB5978. A refusal at 2014. §2014:8.4.1: "In order to use a resource, a statement shall
      *> contain a reference that uniquely identifies that resource." FX is a file-name, which the file control
      *> entry declares (§2014:12.4.4: "The file control entry declares the relevant physical attributes of a
      *> file"), so MOVE FX TO Y names no data item and is refused (COBOL1639). The message cites the 2014
      *> clauses, where it cited §2023:12.4.5 and §2023:8.4.2.1 before the fix.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5978F4.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FX ASSIGN TO "pb5978f4.dat".
       DATA DIVISION.
       FILE SECTION.
       FD FX.
       01 FX-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 Y PIC X(4).
       PROCEDURE DIVISION.
           MOVE FX TO Y
           DISPLAY "NOT REFUSED"
           STOP RUN.
