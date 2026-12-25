      *>--- conformance-case
      *> id: pb3224-set-program-address-unrestricted-first-prototype
      *> rules: [SR-14.9.39.3-22, 2014-SR-14.9.35.2-22,
      *>    2002-SR-14.8.35.2-21]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb3224-set-program-address-unrestricted-first-prototype-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.39.3 SR22 (§2014:14.9.35.2 SR22, §2002:14.8.35.2
      *> SR21): "If identifier-7 references a restricted
      *> program-pointer, identifier-8 shall be the predefined address
      *> NULL or shall reference a program-pointer and the
      *> program-prototypes associated with identifier-7 and
      *> identifier-8 shall have the same signature." UPP, the first
      *> receiver of the marked statement, is unrestricted. RP, the
      *> second one, is restricted to PB3224X, which has one parameter;
      *> the address of the program PB3224Y, which has two, is
      *> restricted to PB3224Y. Fails if the first receiver, being
      *> unrestricted, ends the check for the whole list.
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
<<             SET UPP RP TO ADDRESS OF PROGRAM PB3224Y
           END-IF
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM PB3224N1.
