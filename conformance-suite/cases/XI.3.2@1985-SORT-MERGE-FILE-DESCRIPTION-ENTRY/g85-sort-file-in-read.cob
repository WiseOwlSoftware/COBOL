      *>--- conformance-case
      *> id: g85-sort-file-in-read
      *> rules: [1985-SR-XI.3.2.3-3]
      *> flag: {kind: syntax, at: [85]}
      *> control: g85-sort-file-without-record-control
      *> source-format: fixed
      *>---
      *> §1985:XI.3.2.3 SR3: "no input-output statements may be executed
      *> for this sort or merge file." The marked READ statement names
      *> the sort file. A compiler that looks for a sort-merge file in
      *> the OPEN statement alone accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SORTREFR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SORT-FILE ASSIGN TO "SORTWK".
       DATA DIVISION.
       FILE SECTION.
       SD  SORT-FILE.
       01  SORT-REC PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "CONTROL".
<<         READ SORT-FILE AT END CONTINUE.
           STOP RUN.
