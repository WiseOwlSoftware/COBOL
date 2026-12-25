      *>--- conformance-case
      *> id: constant-record-external-of-a-weak-type
      *> rules: [SR-13.16.3-13]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: constant-record-external-of-a-weak-type-ok
      *> source-format: fixed
      *>---
      *> §2023:13.16.3 SR13: "If the CONSTANT RECORD clause is
      *> specified with the EXTERNAL clause, there shall also be a TYPE
      *> clause that specifies a strongly typed definition." The type T
      *> has no STRONG phrase. Fails if the marked entry is accepted in
      *> silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7ACRW0.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T IS TYPEDEF EXTERNAL.
           05  A PIC X(3) VALUE "ABC".
<<     01  C CONSTANT RECORD EXTERNAL TYPE T.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "RUN"
           STOP RUN.
