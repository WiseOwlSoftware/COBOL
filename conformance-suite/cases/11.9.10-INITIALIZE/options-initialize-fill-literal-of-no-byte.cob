      *>--- conformance-case
      *> id: options-initialize-fill-literal-of-no-byte
      *> rules: [SR-11.9.10.3-1]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: options-initialize-fill-literal-of-no-byte-control
      *> source-format: fixed
      *>---
      *> §2023:11.9.10.3 SR1: "Literal-1 shall specify a one-byte
      *> hexadecimal-alphanumeric literal." X"" is a
      *> hexadecimal-alphanumeric literal, and it is a zero-length
      *> literal (§2023:8.3.3.2.4 GR4), so it has no byte.
      *> Fails if a compiler refuses more than two hexadecimal
      *> digits only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M108IZ.
       OPTIONS.
<<         INITIALIZE ALL TO X"".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
