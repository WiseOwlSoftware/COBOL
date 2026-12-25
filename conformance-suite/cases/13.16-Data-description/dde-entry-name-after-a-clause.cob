      *>--- conformance-case
      *> id: dde-entry-name-after-a-clause
      *> rules: [2014-SR-13.16.2-4, SR-13.16.3-4, 1985-SR-VI.5.3.3-2]
      *> flag: {kind: syntax, at: [85, 2014, 2023]}
      *> control: dde-entry-name-after-a-clause-ok
      *> source-format: fixed
      *>---
      *> §2023:13.16.3 SR4 (§2014:13.16.2 SR4): the entry-name clause shall
      *> immediately follow the level-number.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DDEENA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  PIC X(3) ITEMX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
