      *>--- conformance-case
      *> id: wo2002-entry-convention-cobol
      *> rules: [2002-DOC-B.1-44, 2002-GR-11.8.5.3-2,
      *>    2002-FMT-11.8.5.1, 2002-GR-8.3.1.1.2.5-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7267. §2002:11.8.5.3 GR2: "The meaning of the entry
      *> convention specified by entry-convention-name-1 is
      *> implementor-defined", and §2002:B.1 item 44 asks the
      *> implementor to document the names. WiseOwl COBOL's
      *> determination (docs/CONFORMANCE.md 2002-DOC-B.1-44, shared
      *> with DOC-A.1-64): COBOL is the one entry-convention-name it
      *> defines, the §8.3.2.2 naming convention and mapping (the one
      *> 2014 made the format's COBOL alternative). So at 2002 the
      *> clause is accepted, and the CALL of the contained program by
      *> its name in another case activates it: OUTER, INNER,
      *> OUTER-END. An implementor's choice, so never portable.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WO02ECO.
       OPTIONS.
           ENTRY-CONVENTION IS COBOL.
       PROCEDURE DIVISION.
           DISPLAY "OUTER"
           CALL "wo02eci"
           DISPLAY "OUTER-END"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WO02ECI.
       PROCEDURE DIVISION.
           DISPLAY "INNER"
           GOBACK.
       END PROGRAM WO02ECI.
       END PROGRAM WO02ECO.
