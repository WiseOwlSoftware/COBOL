      *>--- conformance-case
      *> id: pb7805-function-argument-is-a-condition-control
      *> rules: [SR-8.4.3.2.3-8, 2002-SR-8.4.2.2.2-6,
      *>    2014-SR-8.4.2.2.2-8]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> The control of
      *> pb7805-function-argument-is-a-condition:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. ADD1F.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       01 L-R PIC 9(4).
       PROCEDURE DIVISION USING L-X RETURNING L-R.
           COMPUTE L-R = L-X + 1.
           GOBACK.
       END FUNCTION ADD1F.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ARGCND-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION ADD1F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
           05 E PIC 9 OCCURS 3 INDEXED BY IX.
       01 A PIC 9(4) VALUE 1.
       01 R PIC 9(4).
       PROCEDURE DIVISION.
           SET IX TO 2
           COMPUTE R = FUNCTION ADD1F(A)
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM ARGCND-C.
