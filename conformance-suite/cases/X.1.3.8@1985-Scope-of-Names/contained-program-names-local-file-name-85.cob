      *>--- conformance-case
      *> id: contained-program-names-local-file-name-85
      *> rules: [1985-SR-X.1.3.8.2-p1, 1985-SR-X.1.3.3-p3]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: contained-program-names-local-file-name-85-control
      *>---
      *> §1985:X.1.3.8.2 p1: "these names may be referenced only by that
      *> program except when one or more of the names is global and the
      *> program contains other programs"
      *> §1985:X.1.3.3 p3: "may be used only to refer to the object with
      *> which it is associated from within the program in which the
      *> local name is declared"
      *> The contained program names the file-name FA of the program
      *> that contains it, which is not global.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. XLCFO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FA ASSIGN TO "XLCFO.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  FA.
       01  FREC PIC X(5).
       WORKING-STORAGE SECTION.
       01  W-A PIC X(5) VALUE "OUTER".
           88  W-A-ON VALUE "OUTER".
       PROCEDURE DIVISION.
       P-1.
           CALL "XLCFI".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. XLCFI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FB ASSIGN TO "XLCFI.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  FB.
       01  BREC PIC X(5).
       WORKING-STORAGE SECTION.
       01  W-B PIC X(5) VALUE "INNER".
           88  W-B-ON VALUE "INNER".
       PROCEDURE DIVISION.
       I-1.
<<         OPEN OUTPUT FA.
           DISPLAY W-B.
           EXIT PROGRAM.
       END PROGRAM XLCFI.
       END PROGRAM XLCFO.
