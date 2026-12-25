      *>--- conformance-case
      *> id: call-data-pointer-item
      *> rules: [2002-SR-14.8.4.2-1, 2014-SR-14.9.4.2-1, SR-14.9.4.3-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: call-data-pointer-item-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.4.3 SR1 (§2014:14.9.4.2 SR1, §2002:14.8.4.2 SR1):
      *> "Identifier-1 shall be defined as an alphanumeric, national,
      *> or program-pointer data item." P is of class pointer, but its
      *> category is data-pointer. Fails if every item of class pointer
      *> is taken as identifier-1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDPIM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P USAGE POINTER.
       01 PP USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
       MAIN-P.
           SET PP TO ADDRESS OF PROGRAM "CDPIS"
<<         CALL P
           STOP RUN.
       END PROGRAM CDPIM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDPIS.
       PROCEDURE DIVISION.
       S-P.
           DISPLAY "CALLED"
           GOBACK.
       END PROGRAM CDPIS.
