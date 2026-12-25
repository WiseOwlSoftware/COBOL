      *>--- conformance-case
      *> id: pb3224-set-program-address-unrestricted-first-prototype-control
      *> rules: [SR-14.9.39.3-22, 2014-SR-14.9.35.2-22,
      *>    2002-SR-14.8.35.2-21]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of
      *> pb3224-set-program-address-unrestricted-first-prototype: the
      *> sender is the address of PB3224X, the prototype to which the
      *> second receiver is restricted. The statement is not executed:
      *> no program PB3224X exists.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3224X IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC X(2).
       PROCEDURE DIVISION USING L-X.
       END PROGRAM PB3224X.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3224Y IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC X(2).
       01 L-Y PIC X(2).
       PROCEDURE DIVISION USING L-X L-Y.
       END PROGRAM PB3224Y.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3224N1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM PB3224X
           PROGRAM PB3224Y.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 RPT IS TYPEDEF USAGE PROGRAM-POINTER TO PB3224X.
       01 RP TYPE RPT.
       01 UPP USAGE PROGRAM-POINTER.
       01 W PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           IF W = 2
               SET UPP RP TO ADDRESS OF PROGRAM PB3224X
           END-IF
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM PB3224N1.
