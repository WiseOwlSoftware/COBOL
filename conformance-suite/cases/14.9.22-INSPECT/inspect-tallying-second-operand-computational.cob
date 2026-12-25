      *>--- conformance-case
      *> id: inspect-tallying-second-operand-computational
      *> rules: [1985-SR-VI.6.18.3-2, 2002-SR-14.8.21.2-2,
      *>    2014-SR-14.9.21.2-2, SR-14.9.22.3-2]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: inspect-tallying-second-operand-computational-ok
      *> source-format: fixed
      *>---
      *> §1985:VI.6.18.3 SR2, §2002:14.8.21.2 SR2, §2014:14.9.21.2 SR2
      *> and §2023:14.9.22.3 SR2: identifier-3 to identifier-n are
      *> elementary items described as usage display (from 2002 also
      *> national).
      *> The word ALL has two operands: the first is a literal, the
      *> second, identifier-3, is of usage computational. Fails if the
      *> marked line is accepted in silence, as by a compiler that
      *> checks the first operand after ALL only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSTL2C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(4) VALUE "A1A0".
       01 CO PIC 9 COMP VALUE 1.
       01 DI PIC 9 VALUE 1.
       01 N PIC 9 VALUE 0.
       01 NE PIC Z.
       PROCEDURE DIVISION.
       MAIN-P.
<<         INSPECT X TALLYING N FOR ALL "A" CO.
           MOVE N TO NE.
           DISPLAY NE.
           STOP RUN.
