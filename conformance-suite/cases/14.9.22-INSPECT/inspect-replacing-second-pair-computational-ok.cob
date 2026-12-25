      *>--- conformance-case
      *> id: inspect-replacing-second-pair-computational-ok
      *> rules: [1985-SR-VI.6.18.3-2, 2002-SR-14.8.21.2-2,
      *>    2014-SR-14.9.21.2-2, SR-14.9.22.3-2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of inspect-replacing-second-pair-computational:
      *> the same program with the violation removed. Each A becomes 2
      *> and each B becomes 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSRP2C-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(4) VALUE "ABAB".
       01 CO PIC 9 COMP VALUE 1.
       01 DI PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           INSPECT X REPLACING ALL "A" BY "2" "B" BY DI.
           DISPLAY X.
           STOP RUN.
