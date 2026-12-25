      *>--- conformance-case
      *> id: call-by-reference-pointer-second-argument-ok
      *> rules: [2002-SR-14.8.4.2-11, 2014-SR-14.9.4.2-10,
      *>    SR-14.9.4.3-10]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of call-by-reference-pointer-second-argument: the
      *> same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CRPSM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P USAGE POINTER.
       01 X PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
       MAIN-P.
           SET P TO ADDRESS OF X
           CALL "CRPSS" USING BY REFERENCE X BY CONTENT P
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CRPSS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LX PIC X(4).
       01 LP USAGE POINTER.
       PROCEDURE DIVISION USING LX LP.
       S-P.
           IF LP = ADDRESS OF LX DISPLAY "SAME" END-IF
           DISPLAY LX
           GOBACK.
       END PROGRAM CRPSS.
       END PROGRAM CRPSM.
