      *>--- conformance-case
      *> id: dde-any-length-with-global-ok
      *> rules: [2002-SR-13.14.2-16, 2014-SR-13.16.2-17, SR-13.16.3-17]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of dde-any-length-with-global:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DDEALG-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
           CALL "DDEALGS-C" USING W
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DDEALGS-C.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L PIC X ANY LENGTH.
       PROCEDURE DIVISION USING L.
           DISPLAY L
           GOBACK.
       END PROGRAM DDEALGS-C.
       END PROGRAM DDEALG-C.
