      *>--- conformance-case
      *> id: constant-byte-length-any-length
      *> rules: [2002-SR-13.9.2-10, 2014-SR-13.10.2-10, SR-13.10.3-10]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: constant-byte-length-any-length-ok
      *> source-format: fixed
      *>---
      *> §2023:13.10.3 SR10: data-name-1 (BYTE-LENGTH OF) shall not be
      *> described with the ANY LENGTH clause.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONBLAL.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONBLALI.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L PIC X ANY LENGTH.
<<     01  K CONSTANT AS BYTE-LENGTH OF L.
       PROCEDURE DIVISION USING L.
       INNER-PARA.
           GOBACK.
       END PROGRAM CONBLALI.
       END PROGRAM CONBLAL.
