      *>--- conformance-case
      *> id: inspect-numeric-literal-later-replaced
      *> rules: [2002-SR-14.8.21.2-3, 2014-SR-14.9.21.2-3,
      *>    SR-14.9.22.3-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: inspect-numeric-literal-later-operand-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.22.3 SR3, §2014:14.9.21.2 SR3 and §2002:14.8.21.2
      *> SR3: "Each literal shall be an alphanumeric, boolean, or
      *> national literal".
      *> The first operand of the REPLACING phrase is alphanumeric, the
      *> second numeric.
      *> Fails if only the first operand of the list is checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1031INR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  Y PIC X(4) VALUE "1213".
       01  T PIC 99 VALUE 0.
       01  T-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           INSPECT Y TALLYING T FOR ALL "1" ALL "2".
           MOVE T TO T-E.
           DISPLAY T-E.
<<         INSPECT Y REPLACING ALL "1" BY "7" ALL 2 BY "8".
           DISPLAY Y.
           STOP RUN.
