      *>--- conformance-case
      *> id: constant_and_record_entries_of_both_descriptions
      *> rules: [2002-FMT-13.3.1, 2002-FMT-13.1.1]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:13.3.1: after a file description entry, and after a
      *> sort-merge file description entry, constant entries and
      *> record description entries follow in any order.
      *> Each constant is the length of the record after it, and
      *> one file has two records. Three records are written,
      *> sorted by the sort file on the first two characters and
      *> returned: 01B, 02A, 03C.
      *> Fails if a constant entry is refused in the file section,
      *> or if it cuts the entries that follow from their file.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FSECT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "FSECT.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT S ASSIGN TO "FSECT.SRT".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-LEN CONSTANT AS 3.
       01  F-REC PIC X(F-LEN).
       01  F-KEY CONSTANT AS 2.
       01  F-PARTS.
           05  F-K PIC X(F-KEY).
           05  F-D PIC X.
       SD  S.
       01  S-LEN CONSTANT AS 2.
       01  S-REC.
           05  S-K PIC X(S-LEN).
           05  S-D PIC X.
       01  S-ALL PIC X(F-LEN).
       WORKING-STORAGE SECTION.
       01  AT-END-SW PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F
           MOVE "03C" TO F-REC
           WRITE F-REC
           MOVE "01" TO F-K
           MOVE "B" TO F-D
           WRITE F-PARTS
           MOVE "02A" TO F-REC
           WRITE F-REC
           CLOSE F
           SORT S ON ASCENDING KEY S-K
               USING F
               OUTPUT PROCEDURE IS SHOW-THEM
           STOP RUN.
       SHOW-THEM.
           PERFORM UNTIL AT-END-SW = "Y"
               RETURN S RECORD
                   AT END MOVE "Y" TO AT-END-SW
                   NOT AT END DISPLAY S-ALL
               END-RETURN
           END-PERFORM.
