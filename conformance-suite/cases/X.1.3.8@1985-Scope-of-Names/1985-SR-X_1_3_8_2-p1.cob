      *>--- conformance-case
      *> id: 1985-SR-X_1_3_8_2-p1
      *> rules: [1985-SR-X.1.3.8.2-p1, 1985-SR-X.1.3.3-p3]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-X_1_3_8_2-p1-control
      *>---
      *> §1985:X.1.3.8.2 p1: "these names may be referenced only by that
      *> program except when one or more of the names is global and the
      *> program contains other programs"
      *> §1985:X.1.3.3 p3: "may be used only to refer to the object with
      *> which it is associated from within the program in which the
      *> local name is declared"
      *> The contained program names the data-name W-A of the program
      *> that contains it, which is not global.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. XLCDO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FA ASSIGN TO "XLCDO.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  FA.
       01  FREC PIC X(5).
       WORKING-STORAGE SECTION.
       01  W-A PIC X(5) VALUE "OUTER".
           88  W-A-ON VALUE "OUTER".
       PROCEDURE DIVISION.
       P-1.
           CALL "XLCDI".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. XLCDI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FB ASSIGN TO "XLCDI.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  FB.
       01  BREC PIC X(5).
       WORKING-STORAGE SECTION.
       01  W-B PIC X(5) VALUE "INNER".
           88  W-B-ON VALUE "INNER".
       PROCEDURE DIVISION.
       I-1.
<<         MOVE W-A TO W-B.
           DISPLAY W-B.
           EXIT PROGRAM.
       END PROGRAM XLCDI.
       END PROGRAM XLCDO.
