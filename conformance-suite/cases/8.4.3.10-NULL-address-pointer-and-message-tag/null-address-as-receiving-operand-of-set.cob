      *>--- conformance-case
      *> id: null-address-as-receiving-operand-of-set
      *> rules: [2002-SR-8.4.2.10.2-1, 2014-SR-8.4.2.10.2-1,
      *>    SR-8.4.3.10.3-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: null-address-as-receiving-operand-of-set-control
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.10.3 SR1 a: "If the class of the associated data
      *> item is pointer, it may be used only as a sending operand in
      *> an INITIALIZE or a SET statement". §2002:8.4.2.10.2 SR1 and
      *> §2014:8.4.2.10.2 SR1 say the same of the predefined address.
      *> P is of class pointer, so NULL in the marked line is the
      *> predefined address, written as the receiving operand of SET.
      *> Fails if only NULL as an object reference is refused there.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NLADRM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(4).
       01 P USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET P TO ADDRESS OF X
<<         SET NULL TO P
           IF P = NULL
               DISPLAY "NULL"
           ELSE
               DISPLAY "ADDRESS"
           END-IF
           STOP RUN.
       END PROGRAM NLADRM.
