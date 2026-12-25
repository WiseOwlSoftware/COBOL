      *>--- conformance-case
      *> id: constant-byte-length-any-length-ok
      *> rules: [2002-SR-13.9.2-10, 2014-SR-13.10.2-10, SR-13.10.3-10]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of constant-byte-length-any-length:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONBLAL-C.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONBLALI-C.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L PIC X ANY LENGTH.
       PROCEDURE DIVISION USING L.
       INNER-PARA.
           GOBACK.
       END PROGRAM CONBLALI-C.
       END PROGRAM CONBLAL-C.
