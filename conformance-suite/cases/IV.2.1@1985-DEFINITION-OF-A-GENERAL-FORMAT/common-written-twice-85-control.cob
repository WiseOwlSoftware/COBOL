      *>--- conformance-case
      *> id: common-written-twice-85-control
      *> rules: [1985-SR-IV.2.1.4-p3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of common-written-twice-85: the same program with
      *> the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COMTWO-C.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "COMTWOA".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COMTWOA IS COMMON PROGRAM.
       PROCEDURE DIVISION.
       SUB-PARA.
           DISPLAY "SUB".
           EXIT PROGRAM.
       END PROGRAM COMTWOA.
       END PROGRAM COMTWO-C.
