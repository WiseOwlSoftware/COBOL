      *>--- conformance-case
      *> id: common-written-twice-85
      *> rules: [1985-SR-IV.2.1.4-p3, 1985-SR-IV.2.1.5-p3]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: common-written-twice-85-control
      *>---
      *> §1985:IV.2.1.4 p3: of the options that choice indicators
      *> enclose, "a single option may be specified only once". The
      *> PROGRAM-ID paragraph encloses COMMON and INITIAL in choice
      *> indicators, and the marked line writes COMMON twice.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COMTWO.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "COMTWOA".
           STOP RUN.
       IDENTIFICATION DIVISION.
<<     PROGRAM-ID. COMTWOA IS COMMON COMMON PROGRAM.
       PROCEDURE DIVISION.
       SUB-PARA.
           DISPLAY "SUB".
           EXIT PROGRAM.
       END PROGRAM COMTWOA.
       END PROGRAM COMTWO.
