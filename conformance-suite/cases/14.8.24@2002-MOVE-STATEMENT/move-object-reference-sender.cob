      *>--- conformance-case
      *> id: move-object-reference-sender
      *> rules: [2002-SR-14.8.24.2-1, 2014-SR-14.9.24.2-1,
      *>    SR-14.9.25.3-1]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: move-object-reference-sender-control
      *>---
      *> The leg of §2002:14.8.24.2 SR1, §2014:14.9.24.2 SR1,
      *> §2023:14.9.25.3 SR1: identifier-1 is of class object.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MVOBJ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S1 USAGE OBJECT REFERENCE.
       01 S2 PIC X(8) VALUE "ABCD".
       01 X PIC X(8).
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         MOVE S1 TO X.
           DISPLAY "DONE".
           STOP RUN.
