      *>--- conformance-case
      *> id: suite14_group_start_with_first_item
      *> rules: [GR-8.5.1.6.1-p2, GR-8.5.1.6.5-p2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Where an alphanumeric group starts is the implementor's,
      *> except that it is coincident with the first item when that
      *> item is a national data item (§2023:8.5.1.6.1). So G1 and N1
      *> have the same address.
      *> A strongly-typed group that starts with a boolean item keeps
      *> the values of its items when it is moved to another item of
      *> the type (§2023:8.5.1.6.5).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14GSFI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1.
           05  N1  PIC N(2).
           05  X1  PIC X(3).
       01  A1      USAGE POINTER.
       01  A2      USAGE POINTER.
       01  T       TYPEDEF STRONG.
           05  B3  PIC 1(3) USAGE BIT.
           05  X3  PIC X(3).
       01  T1      TYPE T.
       01  T2      TYPE T.
       PROCEDURE DIVISION.
       MAIN-P.
           SET A1 TO ADDRESS OF G1.
           SET A2 TO ADDRESS OF N1.
           IF A1 = A2 DISPLAY "NATIONAL FIRST" END-IF.
           MOVE B"110" TO B3 OF T1.
           MOVE "XYZ" TO X3 OF T1.
           MOVE T1 TO T2.
           IF B3 OF T2 = B"110" AND X3 OF T2 = "XYZ"
               DISPLAY "TYPED GROUP" END-IF.
           STOP RUN.
