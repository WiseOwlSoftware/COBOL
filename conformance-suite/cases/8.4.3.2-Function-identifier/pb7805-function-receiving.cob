      *>--- conformance-case
      *> id: pb7805-function-receiving
      *> rules: [SR-8.4.3.2.3-1, 2002-SR-8.4.2.2.2-1,
      *>    2014-SR-8.4.2.2.2-1, 1985-SR-IV.4.3.8.3.3-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO SR1 of the function-identifier (2002 and 2014 8.4.2.2.2,
      *> 2023 8.4.3.2.3): "A function-identifier shall not be specified
      *> as a receiving operand." The 1985 amendment says the same of
      *> an alphanumeric function (IV.4.3.8.3.3 SR3a).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7805FW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(3) VALUE "abc".
       01 N PIC 9(4) VALUE 1.
       01 R PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "XYZ" TO FUNCTION UPPER-CASE (A).
           STOP RUN.
