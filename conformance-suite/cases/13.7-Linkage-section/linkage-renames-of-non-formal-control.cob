      *>--- conformance-case
      *> id: linkage-renames-of-non-formal-control
      *> rules: [SR-13.7.3-4, 2014-SR-13.7.2-4, 2002-SR-13.6.2-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of linkage-renames-of-non-formal: the record of
      *> the renamed items is an operand of the header too, so L-ZR may
      *> be referenced and is the four characters of Z.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LKRNKM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X(4) VALUE "ABCD".
       01  Z PIC X(4) VALUE "WXYZ".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "LKRNKS" USING A Z
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LKRNKS.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L-A PIC X(4).
       01  L-Z.
           05  L-Z1 PIC X(2).
           05  L-Z2 PIC X(2).
       66  L-ZR RENAMES L-Z1 THRU L-Z2.
       PROCEDURE DIVISION USING L-A L-Z.
       SUB-P.
           DISPLAY L-A
           DISPLAY L-ZR
           EXIT PROGRAM.
       END PROGRAM LKRNKS.
       END PROGRAM LKRNKM.
