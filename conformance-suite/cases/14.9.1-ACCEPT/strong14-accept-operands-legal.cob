      *>--- conformance-case
      *> id: strong14-accept-operands-legal
      *> rules: [SR-14.9.1.3-1, 2014-SR-14.9.1.2-1,
      *>    2002-SR-14.8.1.2-1, SR-14.9.1.3-3, 2014-SR-14.9.1.2-3,
      *>    2002-SR-14.8.1.2-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.1.3 SR1: "Identifier-1 shall reference neither a
      *> strongly-typed group item nor a data item of class index,
      *> message-tag, object, or pointer." SR3: "Identifier-2 shall not
      *> reference a data item of class alphabetic, boolean, index,
      *> message-tag, object, or pointer." (The 2014 and 2002 texts
      *> state the same without message-tag.) An elementary numeric
      *> item is the operand of an ACCEPT from the device and of one
      *> from DATE, and a group of a type that is not STRONG that of an
      *> ACCEPT from the device: it is no strongly-typed group. The program that has the statements is not called.
      *> The control of the flagged tests. Fails if one of the statements
      *> is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14ACM.
       PROCEDURE DIVISION.
           DISPLAY "ACCEPT OPERANDS"
           GOBACK.
       END PROGRAM S14ACM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14ACS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TPT TYPEDEF STRONG.
           05 F1 PIC 9(4).
       01 V TYPE TPT.
       01 WT TYPEDEF.
           05 W1 PIC X(4).
       01 WV TYPE WT.
       01 N PIC 9(8).
       01 IX USAGE INDEX.
       01 OB USAGE OBJECT REFERENCE.
       01 DP USAGE POINTER.
       01 PP USAGE PROGRAM-POINTER.
       01 AL PIC A(8).
       01 BO PIC 1(8).
       PROCEDURE DIVISION.
       P1.
           ACCEPT N.
           ACCEPT WV.
       P2.
           ACCEPT N FROM DATE YYYYMMDD.
       END PROGRAM S14ACS.
