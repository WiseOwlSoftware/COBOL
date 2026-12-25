      *>--- conformance-case
      *> id: call-by-reference-pointer-second-argument
      *> rules: [2002-SR-14.8.4.2-11, 2014-SR-14.9.4.2-10,
      *>    SR-14.9.4.3-10]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: call-by-reference-pointer-second-argument-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.4.3 SR10 (§2014:14.9.4.2 SR10, §2002:14.8.4.2
      *> SR11): "If the BY REFERENCE phrase is specified or implied for
      *> an identifier-2, that identifier shall be neither a
      *> strongly-typed group item nor a data item of class object or
      *> pointer." The first argument complies; the second is of class
      *> pointer. Fails if only the first argument of the USING phrase
      *> is checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CRPSM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P USAGE POINTER.
       01 X PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
       MAIN-P.
           SET P TO ADDRESS OF X
<<         CALL "CRPSS" USING BY REFERENCE X P
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CRPSS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LX PIC X(4).
       01 LP USAGE POINTER.
       PROCEDURE DIVISION USING LX LP.
       S-P.
           IF LP = ADDRESS OF LX DISPLAY "SAME" END-IF
           DISPLAY LX
           GOBACK.
       END PROGRAM CRPSS.
       END PROGRAM CRPSM.
