      *>--- conformance-case
      *> id: 2014-GR-14_6_2_1_2_1-L2_2
      *> rules: [2014-GR-14.6.2.1.2.1-L2.2, 2002-GR-14.5.2.1.2.1-L2.2,
      *>    GR-14.6.2.3.2-L2.3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.6.2.3.2 GRL2.3 (§2014:14.6.2.1.2.1 GRL2.2,
      *> §2002:14.5.2.1.2.1 GRL2.2): "The function, method, or program's
      *> internal file connectors are initialized by setting them to not
      *> be in any open mode."
      *> The function opens its file in its first activation. OPEN is
      *> successful, with the I-O status 00, only when the file connector
      *> is not in an open mode; for one that is, the status is 41. The
      *> second activation, after CLOSE, opens it again.
      *> Fails if a function's file connector is not usable or is in an
      *> open mode at first.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. FNCONN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "fnconn.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       LINKAGE SECTION.
       01 R PIC X(5).
       PROCEDURE DIVISION RETURNING R.
       M-P.
           MOVE SPACES TO R
           OPEN OUTPUT F
           MOVE FS TO R(1:2)
           CLOSE F
           MOVE FS TO R(4:2)
           GOBACK.
       END FUNCTION FNCONN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FNCONM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION FNCONN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(5).
       PROCEDURE DIVISION.
       M-P.
           MOVE FUNCTION FNCONN TO X
           DISPLAY "FIRST " X(1:2) " " X(4:2)
           MOVE FUNCTION FNCONN TO X
           DISPLAY "SECOND " X(1:2) " " X(4:2)
           STOP RUN.
       END PROGRAM FNCONM.
