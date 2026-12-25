      *>--- conformance-case
      *> id: inspect-replacing-second-pair-computational
      *> rules: [1985-SR-VI.6.18.3-2, 2002-SR-14.8.21.2-2,
      *>    2014-SR-14.9.21.2-2, SR-14.9.22.3-2]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: inspect-replacing-second-pair-computational-ok
      *> source-format: fixed
      *>---
      *> §1985:VI.6.18.3 SR2, §2002:14.8.21.2 SR2, §2014:14.9.21.2 SR2
      *> and §2023:14.9.22.3 SR2: identifier-3 to identifier-n are
      *> elementary items described as usage display (from 2002 also
      *> national).
      *> The word ALL has two pairs. The first is of literals; in the
      *> second, the operand after BY, identifier-5, is of usage
      *> computational. Fails if the marked line is accepted in
      *> silence, as by a compiler that checks the first pair after
      *> ALL only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSRP2C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(4) VALUE "ABAB".
       01 CO PIC 9 COMP VALUE 1.
       01 DI PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
<<         INSPECT X REPLACING ALL "A" BY "2" "B" BY CO.
           DISPLAY X.
           STOP RUN.
