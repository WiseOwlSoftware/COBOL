      *>--- conformance-case
      *> id: set-address-of-strong-from-other-type
      *> rules: [SR-14.9.39.3-19, 2014-SR-14.9.35.2-19,
      *>    2002-SR-14.8.35.2-19]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: set-address-of-strong-from-other-type-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.39.3 SR19, second sentence. Data-name-1 of the
      *> marked SET statement is a strongly-typed group item of the type
      *> T-REC, and identifier-6 is a data-pointer restricted to another
      *> type, O-REC. The last sentence is broken as well: a restricted
      *> sender of another type always breaks both.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETAOS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T-REC IS TYPEDEF STRONG.
           05  T-A PIC X(4).
           05  T-B PIC X(8).
       01  O-REC IS TYPEDEF.
           05  O-A PIC X(12).
       01  T-PTR IS TYPEDEF USAGE POINTER TO T-REC.
       01  O-PTR IS TYPEDEF USAGE POINTER TO O-REC.
       01  T-ITEM TYPE T-REC.
       01  PT TYPE T-PTR.
       01  PO TYPE O-PTR.
       01  BT TYPE T-REC BASED.
       01  BO TYPE O-REC BASED.
       PROCEDURE DIVISION.
       MAIN-P.
           SET PT TO ADDRESS OF T-ITEM
           SET PO TO NULL
<<         SET ADDRESS OF BT TO PO
           DISPLAY "DONE"
           STOP RUN.
