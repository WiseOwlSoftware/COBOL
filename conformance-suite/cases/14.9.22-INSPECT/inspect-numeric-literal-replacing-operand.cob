      *>--- conformance-case
      *> id: inspect-numeric-literal-replacing-operand
      *> rules: [1985-SR-VI.6.18.3-3, 2002-SR-14.8.21.2-3,
      *>    2014-SR-14.9.21.2-3, SR-14.9.22.3-3]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: inspect-numeric-literal-places-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.22.3 SR3, §2014:14.9.21.2 SR3 and §2002:14.8.21.2
      *> SR3: "Each literal shall be an alphanumeric, boolean, or
      *> national literal"; §1985:VI.6.18.3 SR3: "Each literal must be
      *> a nonnumeric literal". Literal-1 of a REPLACING phrase is
      *> numeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSNLP01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  Y PIC X(4) VALUE "1212".
       PROCEDURE DIVISION.
       MAIN-P.
<<         INSPECT Y REPLACING ALL 1 BY "2".
           DISPLAY Y.
           MOVE "1212" TO Y.
           INSPECT Y REPLACING ALL "1" BY "3".
           DISPLAY Y.
           MOVE "1212" TO Y.
           INSPECT Y CONVERTING "1" TO "4".
           DISPLAY Y.
           MOVE "1212" TO Y.
           INSPECT Y CONVERTING "1" TO "5".
           DISPLAY Y.
           STOP RUN.
