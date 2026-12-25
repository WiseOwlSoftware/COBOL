      *>--- conformance-case
      *> id: inspect-tallying-for-computational-item
      *> rules: [1985-SR-VI.6.18.3-2, 2002-SR-14.8.21.2-2,
      *>    2014-SR-14.9.21.2-2, SR-14.9.22.3-2]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: inspect-tallying-for-computational-item-control
      *>---
      *> The leg of §1985:VI.6.18.3 SR2, §2002:14.8.21.2 SR2,
      *> §2014:14.9.21.2 SR2, §2023:14.9.22.3 SR2: identifier-3 is
      *> elementary and its usage is not display.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSCOMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(4) VALUE "0001".
       01 CO PIC 9(4) COMP VALUE 1.
       01 DI PIC 9(4) VALUE 1.
       01 N PIC 99 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         INSPECT X TALLYING N FOR ALL CO.
           DISPLAY "DONE".
           STOP RUN.
