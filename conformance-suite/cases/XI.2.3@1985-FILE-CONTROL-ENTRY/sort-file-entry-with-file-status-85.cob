      *>--- conformance-case
      *> id: sort-file-entry-with-file-status-85
      *> rules: [1985-SR-XI.2.3.3-2]
      *> flag: {kind: syntax, at: [85]}
      *> control: sort-file-entry-with-file-status-85-control
      *> source-format: fixed
      *>---
      *> §1985:XI.2.3.3 SR2: "Since file-name-1 represents a sort or
      *> merge file, only the ASSIGN clause is permitted to follow
      *> file-name-1 in the FILE-CONTROL paragraph." The FILE STATUS
      *> clause follows the ASSIGN clause. Fails if only the
      *> ORGANIZATION clause is refused there.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1203SFSF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
<<         SELECT SRT ASSIGN TO "m12sfs.tmp" FILE STATUS IS W-FS.
       DATA DIVISION.
       FILE SECTION.
       SD  SRT.
       01  SRT-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  W-FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
