      *>--- conformance-case
      *> id: move-object-reference-sender-control
      *> rules: [2002-SR-14.8.24.2-1, 2014-SR-14.9.24.2-1,
      *>    SR-14.9.25.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> move-object-reference-sender:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MVOBJ-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S1 USAGE OBJECT REFERENCE.
       01 S2 PIC X(8) VALUE "ABCD".
       01 X PIC X(8).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE S2 TO X.
           DISPLAY "DONE".
           STOP RUN.
