      *>--- conformance-case
      *> id: move-all-symbolic-character-to-numeric
      *> rules: [SR-14.9.25.3-5]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: move-all-symbolic-character-to-numeric-control
      *>---
      *> The leg of §2023:14.9.25.3 SR5: an ALL symbolic-character that
      *> represents no digit moved to a numeric item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MVFNS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SY IS 66.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4).
       01 X PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         MOVE ALL SY TO N.
           DISPLAY "DONE".
           STOP RUN.
