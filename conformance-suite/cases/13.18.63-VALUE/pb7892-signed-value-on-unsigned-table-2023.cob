      *>--- conformance-case
      *> id: pb7892-signed-value-on-unsigned-table-2023
      *> rules: [SR-13.18.63.3-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7892. A refusal: "If a signed numeric literal is
      *> specified, the subject of the entry shall be either a signed
      *> numeric data item or a numeric-edited data item with a
      *> representation of a sign." (§2023:13.18.63.3 SR3.) T has no
      *> sign.
      *> Control: pb7892_signed_value_subjects.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7892B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 T PIC 9 OCCURS 3 VALUE +2 FROM (1) TO (3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "RAN"
           STOP RUN.
