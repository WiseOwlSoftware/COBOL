      *>--- conformance-case
      *> id: dde-sign-with-a-locale-picture
      *> rules: [2002-SR-13.14.2-17, 2014-SR-13.16.2-19, SR-13.16.3-19]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: dde-sign-with-a-locale-picture-ok
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:13.16.3 SR19 (§2002:13.14.2 SR17): with the LOCALE phrase of the
      *> PICTURE clause the SIGN clause shall not be specified. SIGN syntax
      *> rule 1 forbids it too, and no program avoids that.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DDELOCSG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  X PIC +ZZZ9.99 LOCALE SIZE IS 14 SIGN IS LEADING.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
