      *>--- conformance-case
      *> id: pb128-call-constant-by-reference
      *> rules: [SR-14.9.4.3-5, 2014-SR-14.9.4.2-5]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: pb128-call-constant-by-reference-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.4.3 SR5 (§2014:14.9.4.2 SR5): "If the BY REFERENCE
      *> phrase is specified or implied for an identifier-2 and
      *> identifier-2 is not an address-identifier, it is a receiving
      *> operand." No part of a constant record may be one
      *> (§2023:13.18.15.3 SR2, §2014:13.18.15.2 SR2). KA is an item of
      *> a constant record (kb/Work PB128). Fails if the argument is
      *> not taken as a receiving operand.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB128NG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K CONSTANT RECORD.
          05 KA PIC X(4) VALUE "AAAA".
       PROCEDURE DIVISION.
       MAIN-P.
<<         CALL "PB128NS" USING BY REFERENCE KA
           DISPLAY KA
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB128NS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(4).
       PROCEDURE DIVISION USING L.
       S-P.
           MOVE "BBBB" TO L
           GOBACK.
       END PROGRAM PB128NS.
       END PROGRAM PB128NG.
