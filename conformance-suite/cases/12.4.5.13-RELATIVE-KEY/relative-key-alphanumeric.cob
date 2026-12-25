      *>--- conformance-case
      *> id: relative-key-alphanumeric
      *> rules: [SR-12.4.5.13.3-2, 2014-SR-12.4.4.12.2-2,
      *>    2002-SR-12.3.4.13.2-2, 1985-SR-VIII.2.4.3-2]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: relative-key-alphanumeric-control
      *> source-format: fixed
      *>---
      *> §2023:12.4.5.13.3 SR2 (§2014:12.4.4.12.2 SR2,
      *> §2002:12.3.4.13.2 SR2): "Data-name-1 shall reference an
      *> unsigned integer data item whose description does not contain
      *> the picture symbol 'P'." §1985:VIII.2.4.3 SR2: "Data-name-1
      *> must reference an unsigned integer data item". W-RK is alphanumeric: it has no sign,
      *> no decimal point and no P, and it is no integer data item.
      *> Fails if only the sign, the scale and the P are looked for.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M420RKA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "m420rka.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
<<             RELATIVE KEY IS W-RK.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01  W-RK PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "CONTROL".
           STOP RUN.
