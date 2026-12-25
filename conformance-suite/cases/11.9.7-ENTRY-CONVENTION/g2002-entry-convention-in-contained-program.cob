      *>--- conformance-case
      *> id: g2002-entry-convention-in-contained-program
      *> rules: [SR-11.9.7.3-1, 2014-SR-11.9.6.2-1, 2002-SR-11.8.5.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: g2002-entry-convention-in-contained-program-control
      *> source-format: fixed
      *>---
      *> §2023:11.9.7.3 SR1 - "or a program definition that is not
      *> contained within another program": the program INNER is
      *> contained in OUTER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERB.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "INNERD"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERD.
       OPTIONS.
<<         ENTRY-CONVENTION IS COBOL.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "INNERD"
           GOBACK.
       END PROGRAM INNERD.
       END PROGRAM OUTERB.
