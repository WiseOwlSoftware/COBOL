      *>--- conformance-case
      *> id: 2014-SR-14_9_46_2-3-legal
      *> rules: [2014-SR-14.9.46.2-3, 2002-SR-14.8.46.2-3,
      *>    SR-14.9.50.3-3]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2014:14.9.46.2 SR3 (§2002:14.8.46.2 SR3, §2023:14.9.50.3
      *> SR3): the entries of the operand "shall not contain a
      *> VALIDATE-STATUS clause referencing identifier-1 or an item
      *> subordinate to identifier-1". The clause of M, inside REC,
      *> references Z, which is not in REC, so VALIDATE REC is legal.
      *> VALIDATE OTHER-R finds Z valid: the ERROR phrase does not take
      *> effect and M is initialized (§2014:13.18.62.3 GR6), a space
      *> for the "-". Fails if every VALIDATE-STATUS clause inside an
      *> operand is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VSTOK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  OTHER-R.
           05  Z PIC 9.
       01  REC.
           05  A PIC 9.
           05  M PIC X VALIDATE-STATUS "E" WHEN ERROR FOR Z.
       PROCEDURE DIVISION.
       M1.
           MOVE 1 TO A Z
           MOVE "-" TO M
           VALIDATE REC
           VALIDATE OTHER-R
           DISPLAY "[" M "]"
           STOP RUN.
