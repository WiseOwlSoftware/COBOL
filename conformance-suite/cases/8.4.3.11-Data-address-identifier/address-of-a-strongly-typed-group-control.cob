      *>--- conformance-case
      *> id: address-of-a-strongly-typed-group-control
      *> rules: [2002-GR-8.4.2.11.3-2, 2014-GR-8.4.2.11.3-2,
      *>    GR-8.4.3.11.4-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of the two tests of the address of a
      *> strongly-typed group: QT is restricted to the type of S.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADRTYPC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T-REC IS TYPEDEF STRONG.
          05 T-X PIC X(2).
       01 O-REC IS TYPEDEF STRONG.
          05 O-X PIC 9(4).
       01 PT IS TYPEDEF USAGE POINTER TO T-REC.
       01 OT IS TYPEDEF USAGE POINTER TO O-REC.
       01 S TYPE T-REC.
       01 QT TYPE PT.
       01 QO TYPE OT.
       01 Q USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-P.
           SET QT TO ADDRESS OF S
           IF QT = ADDRESS OF S DISPLAY "SAME"
               ELSE DISPLAY "NOT" END-IF
           STOP RUN.
