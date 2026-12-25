      *>--- conformance-case
      *> id: address-of-a-strongly-typed-group-in-a-pointer-to-another-type
      *> rules: [2002-GR-8.4.2.11.3-2, 2014-GR-8.4.2.11.3-2,
      *>    GR-8.4.3.11.4-2]
      *> flag: {kind: syntax, at: {from: 2002}, why: "The rule
      *>    gives the type of the address, which SET requires of the
      *>    source text"}
      *> control: address-of-a-strongly-typed-group-control
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.11.4 GR2: "If identifier-1 is a strongly-typed
      *> group item or a restricted data-pointer, the
      *> data-address-identifier is a restricted data-pointer" and is
      *> restricted to the type of identifier-1 (§2014:8.4.2.11.3 GR2,
      *> §2002:8.4.2.11.3 GR2). The SET statement lets only a pointer
      *> restricted to the same type take it (§2023:14.9.39.3 SR19).
      *> QO is restricted to O-REC, and S is of the type T-REC. A
      *> compiler that knows only that the address is restricted, not
      *> to which type, fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADRTYPO.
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
<<         SET QO TO ADDRESS OF S
           IF QT = ADDRESS OF S DISPLAY "SAME"
               ELSE DISPLAY "NOT" END-IF
           STOP RUN.
