      *>--- conformance-case
      *> id: 2002-SR-8_4_2_11_2-2-2-of-2002-control
      *> rules: [2002-SR-8.4.2.11.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> The control of
      *> 2002-SR-8_4_2_11_2-2-2-of-2002:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PSR2B-02-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  O USAGE OBJECT REFERENCE.
       01  T-REC IS TYPEDEF STRONG.
           05 T-A PIC X(4).
       01  S TYPE T-REC.
       01  P USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET P TO ADDRESS OF P
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM PSR2B-02-C.
