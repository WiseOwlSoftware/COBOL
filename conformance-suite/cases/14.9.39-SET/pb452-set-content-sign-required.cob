      *>--- conformance-case
      *> id: pb452-set-content-sign-required
      *> rules: [GR-14.9.39.4-32, 2014-SR-14.9.35.2-31]
      *> requires: [A.3-16]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: the minimum range of BINARY-SHORT SIGNED is
      *>    symmetric, and "The implementor may allow a wider range"
      *>    (§2023:13.18.60.4 GR12), so the implementor decides whether
      *>    the two values farthest from zero differ in absolute value.
      *> §2023:14.9.39.3 SR31 a), §2014:14.9.35.2 SR31 b). Where they
      *> differ, the SIGN phrase shall be specified. In WiseOwl COBOL
      *> they are -32768 and 32767 (docs/CONFORMANCE.md DOC-A.1-208).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB452SIGNREQUIRED.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-BINARY USAGE BINARY-SHORT SIGNED.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET CONTENT OF WS-BINARY TO FARTHEST-FROM-ZERO
           DISPLAY "DONE"
           STOP RUN.
