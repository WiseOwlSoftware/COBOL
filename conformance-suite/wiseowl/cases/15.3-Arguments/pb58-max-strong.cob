*>--- conformance-case
*> id: pb58-max-strong
*> rules: [AR-15.3-2, 2014-AR-15.3-2, 2014-AR-15.55.2-1, AR-15.59.3-1]
*> source-format: free
*> portable: unverified
*>---
*> §2023:15.59.3 AR1: argument-1 shall not be "of class boolean,
*> message-tag, object, or pointer, nor shall it be a strongly-typed group
*> item". SG is a group item of a type declared with STRONG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGMAXSTRONG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X3    PIC X(3) VALUE "ABC".
       01 X1    PIC X VALUE "A".
       01 N9    PIC 9(3) VALUE 5.
       01 N9V   PIC 9(3)V99 VALUE 5.5.
       01 S9    PIC S9(3) VALUE 5.
       01 C9    PIC 9(3) COMP VALUE 5.
       01 NAT   PIC N(2) VALUE N"AB".
       01 R     PIC S9(9)V99.
       01 T     PIC 9(4).
       01 A20   PIC X(20).
       01 TDEF  TYPEDEF STRONG.
          05 TF PIC X(2).
       01 SG    TYPE TDEF.
       PROCEDURE DIVISION.
           MOVE FUNCTION MAX(SG "AB") TO A20.
           STOP RUN.
