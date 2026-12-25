      *>--- conformance-case
      *> id: address-of-a-restricted-pointer
      *> rules: [2002-GR-8.4.2.11.3-2, 2014-GR-8.4.2.11.3-2,
      *>    GR-8.4.3.11.4-2, 2002-SR-14.8.35.2-19, 2014-SR-14.9.35.2-19,
      *>    SR-14.9.39.3-19]
      *> flag: {kind: syntax, at: {from: 2002}, why: "The rule gives the
      *>    type of the address, which SET requires of the source text"}
      *> control: address-of-a-restricted-pointer-control
      *> source-format: fixed
      *>---
      *> §2002:8.4.2.11.3 GR2: where identifier-1 is a restricted
      *> data-pointer, "the data-address-identifier is a restricted
      *> data-pointer that is restricted to the type of identifier-1."
      *> §2002:14.8.35.2 SR19: "If identifier-6 references a restricted
      *> data-pointer", identifier-5 shall be restricted to the same
      *> type. PTR is of the type PT, so its address is restricted to
      *> PT, and Q is restricted to no type. A compiler that takes the
      *> address for an unrestricted pointer accepts the statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADRPTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T-REC IS TYPEDEF STRONG.
          05 T-X PIC X(2).
       01 PT IS TYPEDEF USAGE POINTER TO T-REC.
       01 PTR TYPE PT.
       01 QT IS TYPEDEF USAGE POINTER TO PT.
       01 Q USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-P.
<<       SET Q TO ADDRESS OF PTR
           IF Q = ADDRESS OF PTR DISPLAY "SAME"
               ELSE DISPLAY "NOT" END-IF
           STOP RUN.
