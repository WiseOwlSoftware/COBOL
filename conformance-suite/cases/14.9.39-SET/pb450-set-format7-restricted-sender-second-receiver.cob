      *>--- conformance-case
      *> id: pb450-set-format7-restricted-sender-second-receiver
      *> rules: [SR-14.9.39.3-19, 2014-SR-14.9.35.2-19,
      *>    2002-SR-14.8.35.2-19]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb450-set-format7-restricted-sender-second-receiver-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.39.3 SR19 (§2014:14.9.35.2 SR19, §2002:14.8.35.2
      *> SR19): "If identifier-6 references a restricted data-pointer,
      *> either identifier-5 shall reference a data-pointer restricted
      *> to the same type or data-name-1 shall be a typed item of the
      *> type to which identifier-6 is restricted." The first receiver
      *> of the marked statement, ADDRESS OF B1, is of the type TT, to
      *> which P-R is restricted. The second one, P2, is an
      *> unrestricted data-pointer. Fails if the restriction is checked
      *> against the first receiver only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB450R2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TT TYPEDEF STRONG.
          05 TT-A PIC X(4).
       01 PTR-T TYPEDEF USAGE POINTER TO TT.
       01 R-INST TYPE TT.
       01 P-R TYPE PTR-T.
       01 P2 USAGE POINTER.
       01 B1 BASED TYPE TT.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABCD" TO TT-A OF R-INST
           SET P-R TO ADDRESS OF R-INST
<<         SET ADDRESS OF B1 P2 TO P-R
           DISPLAY TT-A OF B1
           STOP RUN.
