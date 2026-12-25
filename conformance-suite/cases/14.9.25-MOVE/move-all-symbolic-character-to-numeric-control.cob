      *>--- conformance-case
      *> id: move-all-symbolic-character-to-numeric-control
      *> rules: [SR-14.9.25.3-5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> The control of
      *> move-all-symbolic-character-to-numeric:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MVFNS-C.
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
           MOVE ALL SY TO X.
           DISPLAY "DONE".
           STOP RUN.
