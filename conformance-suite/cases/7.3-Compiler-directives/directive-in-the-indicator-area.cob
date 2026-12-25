      *>--- conformance-case
      *> id: directive-in-the-indicator-area
      *> rules: [SR-7.3.3-3, 2014-SR-7.3.2-3, 2002-SR-7.2.2-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: directive_in_the_program_text_area
      *> source-format: fixed
      *>---
      *> §2023:7.3.3 SR3 (§2014:7.3.2 SR3, §2002:7.2.2 SR3): "When the
      *> reference format is fixed-form, a compiler directive shall be
      *> written in the program-text area". The DEFINE directive on the
      *> marked line begins in column 7, the indicator area.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DIRAREA.
       PROCEDURE DIVISION.
       MAIN-P.
<<    >>DEFINE X AS 1
       >>IF X = 1
           DISPLAY "DEFINED".
       >>END-IF
           STOP RUN.
