      *>--- conformance-case
      *> id: 1985-SR-IV_4_3_8_1-3-paragraph-of-other-program-control
      *> rules: [1985-SR-IV.4.3.8.1-3, 1985-SR-IV.4.3.8.1-L2.6]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of 1985-SR-IV_4_3_8_1-3-paragraph-of-other-program:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RR85XPG-C.
       PROCEDURE DIVISION.
       PO.
           CALL "RR85XPI".
           STOP RUN.
       PX.
           DISPLAY "PX".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RR85XPI.
       PROCEDURE DIVISION.
       PI.
           DISPLAY "OK".
           EXIT PROGRAM.
       END PROGRAM RR85XPI.
       END PROGRAM RR85XPG-C.
