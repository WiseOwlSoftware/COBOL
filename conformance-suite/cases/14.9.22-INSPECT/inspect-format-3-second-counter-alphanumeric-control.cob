      *>--- conformance-case
      *> id: inspect-format-3-second-counter-alphanumeric-control
      *> rules: [SR-14.9.22.3-5, 2014-SR-14.9.21.2-5,
      *>    2002-SR-14.8.21.2-5, 1985-SR-VI.6.18.3-6]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of inspect-format-3-second-counter-alphanumeric:
      *> the second counter is numeric. "A" stands 4 times in X and "X"
      *> once.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSF3C2C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(5) VALUE "AAXAA".
       01 NC PIC 9(3) VALUE 0.
       01 ND PIC 9(3) VALUE 0.
       01 CT PIC X(3) VALUE "000".
       01 NC-E PIC Z9.
       01 ND-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INSPECT X TALLYING NC FOR ALL "A" ND FOR ALL "X"
               REPLACING ALL "A" BY "C".
           MOVE NC TO NC-E.
           MOVE ND TO ND-E.
           DISPLAY NC-E " " ND-E " " X.
           STOP RUN.
