      *>--- conformance-case
      *> id: 2014-SR-11_10_2-3-control
      *> rules: [2014-SR-11.10.2-3, 2014-SR-8.4.5.2-p1,
      *>    2002-SR-11.9.2-3, SR-11.10.3-3, 2002-SR-8.4.5.2-p1,
      *>    SR-8.4.6.3-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-11_10_2-3:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S19DOUTK.
       PROCEDURE DIVISION.
           DISPLAY "RUN"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S19DMIDK.
       PROCEDURE DIVISION.
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S19DLEAFK.
       PROCEDURE DIVISION.
           GOBACK.
       END PROGRAM S19DLEAFK.
       END PROGRAM S19DMIDK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S19DLF2K.
       PROCEDURE DIVISION.
           GOBACK.
       END PROGRAM S19DLF2K.
       END PROGRAM S19DOUTK.
