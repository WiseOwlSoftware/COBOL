      *>--- conformance-case
      *> id: sort-file-described-in-the-container-only-85
      *> rules: [1985-SR-XI.2.3.3-1]
      *> flag: {kind: syntax, at: [85]}
      *> control: sort-file-described-in-both-programs-85
      *> source-format: fixed
      *>---
      *> §1985:XI.2.3.3 SR1: "Each sort or merge file specified in the
      *> SELECT clause must have a sort-merge file description entry in
      *> the Data Division of the same program." The contained program
      *> selects SRT and does not describe it; the containing program
      *> selects and describes a sort file of that name. A compiler that
      *> looks for the entry in the containing program as well accepts
      *> the contained one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M21SFO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SRT ASSIGN TO "M21SF.TMP".
       DATA DIVISION.
       FILE SECTION.
       SD  SRT.
       01  SRT-REC.
           05  SRT-K PIC X(2).
       PROCEDURE DIVISION.
       OUTER-P.
           CALL "M21SFI".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M21SFI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
<<         SELECT SRT ASSIGN TO "M21SF.TMP".
       PROCEDURE DIVISION.
       INNER-P.
           DISPLAY "DONE".
           EXIT PROGRAM.
       END PROGRAM M21SFI.
       END PROGRAM M21SFO.
