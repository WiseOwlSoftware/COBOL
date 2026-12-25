      *>--- conformance-case
      *> id: 2002-SR-8_4_2_11_2-4-2-of-2002
      *> rules: [2002-SR-8.4.2.11.2-3]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [2002]}
      *> control: 2002-SR-8_4_2_11_2-4-2-of-2002-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PSR4B-02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  BR.
           05 B1 PIC 1(3) USAGE BIT.
           05 B2 PIC 1(5) USAGE BIT.
       01  BT.
           05 BX PIC 1(8) USAGE BIT OCCURS 3.
       01  I PIC 9 VALUE 1.
       01  P USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         SET P TO ADDRESS OF BX(I)
           STOP RUN.
       END PROGRAM PSR4B-02.
