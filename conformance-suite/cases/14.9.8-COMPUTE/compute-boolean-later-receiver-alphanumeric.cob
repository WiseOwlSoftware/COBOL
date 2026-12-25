      *>--- conformance-case
      *> id: compute-boolean-later-receiver-alphanumeric
      *> rules: [SR-14.9.8.3-2, 2014-SR-14.9.7.2-2,
      *>    2002-SR-14.8.7.2-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: compute-boolean-later-receiver-alphanumeric-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.8.3 SR2 (§2014:14.9.7.2 SR2, §2002:14.8.7.2 SR2):
      *> "Identifier-2 shall reference an elementary boolean data
      *> item." The first receiver of the marked line is boolean, the
      *> second alphanumeric. Fails if only the first receiver is
      *> checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CMPLRB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 1(4) VALUE B"1010".
       01 B PIC 1(4) VALUE B"0110".
       01 R PIC 1(4) VALUE B"0000".
       01 S PIC 1(4) VALUE B"0000".
       01 X PIC X(4) VALUE "0000".
       PROCEDURE DIVISION.
       MAIN-P.
<<         COMPUTE R X = A B-AND B
           IF R = B"0010" AND S = B"0000" DISPLAY "R ONLY" END-IF
           IF R = B"0010" AND S = B"0010" DISPLAY "BOTH" END-IF
           STOP RUN.
