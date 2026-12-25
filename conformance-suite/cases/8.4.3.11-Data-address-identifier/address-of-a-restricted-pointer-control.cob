      *>--- conformance-case
      *> id: address-of-a-restricted-pointer-control
      *> rules: [2002-GR-8.4.2.11.3-2, 2014-GR-8.4.2.11.3-2,
      *>    GR-8.4.3.11.4-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of address-of-a-restricted-pointer: the type of the
      *> receiving pointer is restricted to PT, the type of PTR, as the
      *> address of PTR is. §2002:8.4.2.11.3 GR2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADRPTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T-REC IS TYPEDEF STRONG.
          05 T-X PIC X(2).
       01 PT IS TYPEDEF USAGE POINTER TO T-REC.
       01 PTR TYPE PT.
       01 QT IS TYPEDEF USAGE POINTER TO PT.
       01 Q TYPE QT.
       PROCEDURE DIVISION.
       MAIN-P.
           SET Q TO ADDRESS OF PTR
           IF Q = ADDRESS OF PTR DISPLAY "SAME"
               ELSE DISPLAY "NOT" END-IF
           STOP RUN.
