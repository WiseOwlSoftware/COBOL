      *>--- conformance-case
      *> id: 2014-SR-14_9_4_2-2-ok
      *> rules: [2014-SR-14.9.4.2-2, SR-14.9.4.3-2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-14_9_4_2-2:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR2Z-C.
       PROCEDURE DIVISION.
       MAIN.
           CALL "SR2S-C"
           DISPLAY "CALLED"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR2S-C.
       PROCEDURE DIVISION.
       S1.
           GOBACK.
       END PROGRAM SR2S-C.
       END PROGRAM SR2Z-C.
