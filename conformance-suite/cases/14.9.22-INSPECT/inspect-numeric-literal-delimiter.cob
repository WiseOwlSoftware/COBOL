      *>--- conformance-case
      *> id: inspect-numeric-literal-delimiter
      *> rules: [2002-SR-14.8.21.2-3, 2014-SR-14.9.21.2-3,
      *>    SR-14.9.22.3-3, 1985-SR-VI.6.18.3-3]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: inspect-delimiter-and-converting-operands-control
      *> requires: [A.3-15]
      *> source-format: fixed
      *>---
      *> §2023:14.9.22.3 SR3 (§2002:14.8.21.2 SR3, §2014:14.9.21.2
      *> SR3; §1985:VI.6.18.3 SR3, "Each literal must be a nonnumeric
      *> literal"): "Each literal shall be an alphanumeric, boolean, or
      *> national literal." Literal-2, of BEFORE, is numeric; literal-1
      *> is not written.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSDEL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(4) VALUE "AB1A".
       01 N PIC 9 VALUE 0.
       01 E PIC 9(4) BINARY VALUE 7.
       01 Y PIC X(2) VALUE "YZ".
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         INSPECT X TALLYING N FOR CHARACTERS BEFORE INITIAL 1.
           IF N = 2 DISPLAY "TWO BEFORE" ELSE DISPLAY "WRONG".
           INSPECT X CONVERTING "AB" TO Y.
           DISPLAY X.
           STOP RUN.
