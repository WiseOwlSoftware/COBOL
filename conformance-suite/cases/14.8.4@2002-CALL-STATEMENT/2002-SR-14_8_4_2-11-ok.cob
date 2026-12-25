      *>--- conformance-case
      *> id: 2002-SR-14_8_4_2-11-ok
      *> rules: [2002-SR-14.8.4.2-11, 2014-SR-14.9.4.2-10,
      *>    SR-14.9.4.3-10]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2002-SR-14_8_4_2-11:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR11C-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P USAGE POINTER.
       01 X PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
           SET P TO ADDRESS OF X
           CALL "SR11S-C" USING BY CONTENT P
           IF P = ADDRESS OF X DISPLAY "P KEPT" END-IF
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR11S-C.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LP USAGE POINTER.
       01 LX PIC X(4) BASED.
       PROCEDURE DIVISION USING LP.
           SET ADDRESS OF LX TO LP
           DISPLAY "LX=" LX
           SET LP TO NULL
           GOBACK.
       END PROGRAM SR11S-C.
       END PROGRAM SR11C-C.
